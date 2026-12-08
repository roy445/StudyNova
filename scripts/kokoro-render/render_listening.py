#!/usr/bin/env python3
"""
Kokoro OFFLINE per-segment renderer for StudyNova listening sets.

Reads a JSON input file (see export_scripts.py, or samples/sample_input.json)
with one entry per listening set:
    {"setId": "<uuid>", "zone": "ielts"|"toeic", "part": "1".."4",
     "title": "...", "script": "...", "questionCount": 5, "voice": "<optional override>"}

For every set it:
  1. Splits the script into ONE SEGMENT PER QUESTION with the SAME rules as
     src/lib/listening-sync.ts `splitScriptIntoSegments` (sentence split,
     sentences dealt round-robin as evenly as possible, in order, qIndex 0..n-1).
  2. Renders each segment to speech with Kokoro (offline, local machine only).
  3. Writes one MP3 per segment, named with an OPAQUE id -- never the set
     title, zone, or question number:
         seg_<uuid5(setId + ":" + qIndex)>.mp3
     The uuid is deterministic, so re-running the script maps to the same
     filenames (idempotent: existing outputs are skipped unless --force).
  4. Measures every MP3 with ffprobe and builds the set timeline:
     startSec/endSec accumulate back-to-back from the MEASURED durations
     (no estimates -- segments written to the DB get estimated: false).
  5. Writes manifest.json (setId -> segments, durations, voice, char counts)
     and segments.sql (UPDATE listening_sets SET segments = ... WHERE id = ...).

Audio is NEVER served from a public URL. The MP3s are uploaded to internal
storage (Vercel Blob or S3 -- see README.md) and the segments JSONB stores
the internal URL + object id; clients only ever receive short-lived
/api/audio/listening proxy URLs (see src/lib/listening-sync.ts).

Pre-processing (documented, deterministic):
  * Speaker labels ("Receptionist: ...", "Ms. Chen: ...") are stripped --
    otherwise Kokoro would read the name aloud. The stored segment `text`
    keeps the label stripped too, so text and audio always match.
  * Lines that are mostly CJK (e.g. the Chinese instruction line at the top
    of TOEIC Part 2 scripts, "請聽問題，選出最適合的回答。") are dropped
    from the audio text -- Kokoro-82M is English-only and would misread them.
    The dropped lines are logged and listed in the manifest as `droppedLines`.
  * TOEIC Part 1 scripts used to be Chinese photo descriptions and were
    SKIPPED here. They were rewritten to original English on 2026-12-07
    (Wei's decision), so they now render normally; the CJK-ratio guard
    below stays as a safety net. Rendering now goes through the cloud
    pipeline (scripts/cloud-tts-render/) first; this file is the fallback.

Voices (Kokoro-82M, lang_code 'a' = American English, 'b' = British):
  * IELTS default: bf_emma  (British female -- matches IELTS en-GB)
  * TOEIC default: af_heart (American female -- matches TOEIC en-US)
  Change with --voice-ielts / --voice-toeic, or per-set "voice" in the JSON.
  A voice ID's prefix must match its lang_code (af_/am_ -> 'a', bf_/bm_ -> 'b').

Requirements (offline machine -- this VM or Wei's PC, NEVER Vercel):
  * Python 3.10+ with `pip install kokoro` (pulls torch CPU + deps, ~1 GB)
  * ffmpeg + ffprobe on PATH (MP3 encode + duration measurement)
  * Kokoro weights (~330 MB) download once from HuggingFace on first run.

Usage:
  python render_listening.py --input samples/sample_input.json
  python render_listening.py --input all_sets.json --force
  python render_listening.py --input all_sets.json --base-url https://<blob-host>
  python render_listening.py --input all_sets.json --limit-sets 2 --dry-run
"""

from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
import sys
import uuid
from pathlib import Path

# ---------------------------------------------------------------------------
# Defaults
# ---------------------------------------------------------------------------

DEFAULT_VOICES = {"ielts": "bf_emma", "toeic": "af_heart"}
# Kokoro lang_code per voice prefix: a* = American, b* = British.
LANG_CODE_FOR_PREFIX = {"a": "a", "b": "b"}

HERE = Path(__file__).resolve().parent
DEFAULT_OUT = HERE / "output"

# ---------------------------------------------------------------------------
# Split logic -- MUST mirror src/lib/listening-sync.ts splitScriptIntoSegments
# ---------------------------------------------------------------------------

# TS: script.split(/(?<=[.!?。！？；：])\s+|\n+/)
SENTENCE_SPLIT_RE = re.compile(r"(?<=[.!?。！？；：])\s+|\n+")


# Title / abbreviation dots that must NOT end a sentence. Mirrors
# src/lib/listening-sync.ts exactly (same abbreviations, same placeholder)
# so the server timeline and the rendered audio never diverge.
_ABBREV_RE = re.compile(r"\b(Mr|Ms|Mrs|Dr|Prof|Sr|Jr|St|Mt|vs|etc|e\.g|i\.e|p\.m|a\.m)\.")
_INITIAL_RE = re.compile(r"\b([A-Z])\.(?=\s+[A-Z]\.)")

def split_script_sentences(script: str) -> list[str]:
    guarded = _ABBREV_RE.sub(lambda m: m.group(0)[:-1] + "\ue000", script)
    guarded = _INITIAL_RE.sub(lambda m: m.group(1) + "\ue000", guarded)
    return [s.replace("\ue000", ".").strip() for s in SENTENCE_SPLIT_RE.split(guarded) if s.strip()]


def split_script_into_segments(script: str, question_count: int) -> list[str]:
    """One text chunk per question, same dealing rule as listening-sync.ts."""
    if question_count <= 0:
        return []
    sentences = split_script_sentences(script)
    chunks: list[str] = []
    if not sentences:
        chunk = script.strip()
        chunks = [chunk] * question_count
    elif len(sentences) <= question_count:
        chunks = [sentences[i % len(sentences)] for i in range(question_count)]
    else:
        base = len(sentences) // question_count
        extra = len(sentences) % question_count
        idx = 0
        for _ in range(question_count):
            take = base + (1 if extra > 0 else 0)
            extra = max(0, extra - 1)
            chunks.append(" ".join(sentences[idx:idx + take]))
            idx += take
    return chunks


# ---------------------------------------------------------------------------
# Text pre-processing for TTS
# ---------------------------------------------------------------------------

CJK_RE = re.compile(r"[\u4e00-\u9fff]")
# "Conversation 1" / "Talk 2" headers embedded anywhere in a chunk.
HEADER_PHRASE_RE = re.compile(r"\b(?:Conversation|Talk)\s+\d+\b\.?\s*", re.IGNORECASE)
# Title prefixes that precede a speaker name: "Ms. Chen:" -> "Chen:".
TITLE_PREFIX_RE = re.compile(r"\b(?:Ms|Mr|Mrs|Dr)\.\s+(?=[A-Z][A-Za-z]+:)")
# Speaker labels at a chunk start or after sentence punctuation:
# "Receptionist: ...", "... today? Maya: It is ...", "Chen: Good morning".
SPEAKER_LABEL_RE = re.compile(r"(^|[.!?]\s+)([A-Z][A-Za-z]{1,20}):\s+")


def cjk_ratio(text: str) -> float:
    if not text:
        return 0.0
    return len(CJK_RE.findall(text)) / len(text)


def clean_for_tts(text: str) -> tuple[str, list[str]]:
    """Strip headers, speaker labels + CJK-majority sentences.

    Works sentence-wise (chunks are already space-joined, so a Chinese
    instruction line or a 'Conversation 2' header can sit mid-chunk).
    Title abbreviations (Ms./Mr./Mrs./Dr.) are protected first so the
    sentence split does not cut "Ms. Lin:" into a stray "Ms." fragment;
    a vocative "Yes, Ms. Lin." is kept as natural speech.
    Returns (clean, dropped).
    """
    protected = re.sub(r"\b(Ms|Mr|Mrs|Dr)\.\s+", lambda m: m.group(1) + "\x00", text)
    dropped: list[str] = []
    kept: list[str] = []
    for sent in split_script_sentences(protected):
        if HEADER_PHRASE_RE.search(sent) and len(sent) < 40:
            dropped.append(sent.replace("\x00", ". "))
            continue
        if cjk_ratio(sent) > 0.5:
            dropped.append(sent.replace("\x00", ". "))
            continue
        kept.append(sent)
    cleaned = " ".join(kept)
    # Headers embedded inside a kept sentence (e.g. "... Thursday. Conversation 2
    # Ms. Chen: Hello ...") -- strip the phrase, keep the dialogue, log it.
    for m in HEADER_PHRASE_RE.finditer(cleaned):
        dropped.append(f"header: {m.group(0).strip()}")
    cleaned = HEADER_PHRASE_RE.sub("", cleaned)
    cleaned = cleaned.replace("\x00", ". ")
    # "Ms. Chen:" -> "Chen:" -> (label strip) -> "".
    cleaned = TITLE_PREFIX_RE.sub("", cleaned)
    cleaned = SPEAKER_LABEL_RE.sub(r"\1", cleaned)
    cleaned = re.sub(r"\s+", " ", cleaned).strip()
    return cleaned, dropped


def segment_filename(set_id: str, q_index: int) -> str:
    """Opaque, deterministic filename -- no title/zone/question in the name."""
    return f"seg_{uuid.uuid5(uuid.NAMESPACE_URL, f'{set_id}:{q_index}')}.mp3"


# ---------------------------------------------------------------------------
# Audio: Kokoro render + ffprobe measure
# ---------------------------------------------------------------------------

class KokoroRenderer:
    """Thin wrapper around the `kokoro` package, one KPipeline per lang."""

    def __init__(self, speed: float = 1.0):
        self.speed = speed
        self._pipelines: dict[str, object] = {}

    def _pipeline(self, lang_code: str):
        if lang_code not in self._pipelines:
            from kokoro import KPipeline  # imported lazily (heavy: torch)

            self._pipelines[lang_code] = KPipeline(lang_code=lang_code)
        return self._pipelines[lang_code]

    def render_wav(self, text: str, voice: str, wav_path: Path) -> None:
        lang_code = LANG_CODE_FOR_PREFIX[voice[0]]
        pipeline = self._pipeline(lang_code)
        # KPipeline yields (graphemes, phonemes, audio) chunks; concatenate.
        import numpy as np
        import soundfile as sf

        chunks = []
        for _, _, audio in pipeline(text, voice=voice, speed=self.speed):
            chunks.append(audio)
        if not chunks:
            raise RuntimeError(f"Kokoro produced no audio for voice={voice}")
        audio = np.concatenate(chunks)
        sf.write(str(wav_path), audio, 24000)


def ffprobe_duration_sec(path: Path) -> float:
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration",
         "-of", "default=noprint_wrappers=1:nokey=1", str(path)],
        capture_output=True, text=True, check=True,
    )
    return float(out.stdout.strip())


def wav_to_mp3(wav_path: Path, mp3_path: Path, bitrate: str = "96k") -> None:
    subprocess.run(
        ["ffmpeg", "-y", "-v", "error", "-i", str(wav_path),
         "-codec:a", "libmp3lame", "-b:a", bitrate, str(mp3_path)],
        check=True,
    )


# ---------------------------------------------------------------------------
# Main pipeline
# ---------------------------------------------------------------------------

def load_input(path: Path) -> list[dict]:
    data = json.loads(path.read_text(encoding="utf-8"))
    if isinstance(data, dict):
        data = data.get("sets", [])
    return data


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--input", required=True, help="JSON input file (see export_scripts.py)")
    ap.add_argument("--output-dir", default=str(DEFAULT_OUT), help="MP3 output dir")
    ap.add_argument("--voice-ielts", default=DEFAULT_VOICES["ielts"])
    ap.add_argument("--voice-toeic", default=DEFAULT_VOICES["toeic"])
    ap.add_argument("--speed", type=float, default=1.0, help="Kokoro speed (1.0 = normal)")
    ap.add_argument("--force", action="store_true", help="Re-render existing MP3s")
    ap.add_argument("--dry-run", action="store_true",
                    help="Split + plan only, no Kokoro, no files")
    ap.add_argument("--limit-sets", type=int, default=0, help="Render only first N sets")
    ap.add_argument("--base-url", default="",
                    help="Internal storage base URL for audioUrl in segments.sql, "
                         "e.g. https://<blob-host>. If empty, audioUrl is written as "
                         "__BLOB_BASE_URL__/<filename> placeholder -- replace after upload.")
    ap.add_argument("--manifest", default="", help="Manifest JSON path (default: <output-dir>/manifest.json)")
    ap.add_argument("--sql-out", default="", help="SQL path (default: <output-dir>/segments.sql)")
    args = ap.parse_args()

    out_dir = Path(args.output_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    manifest_path = Path(args.manifest) if args.manifest else out_dir / "manifest.json"
    sql_path = Path(args.sql_out) if args.sql_out else out_dir / "segments.sql"
    voices = {"ielts": args.voice_ielts, "toeic": args.voice_toeic}

    sets = load_input(Path(args.input))
    if args.limit_sets:
        sets = sets[: args.limit_sets]
    print(f"Sets to process: {len(sets)}")

    renderer = None if args.dry_run else KokoroRenderer(speed=args.speed)
    manifest_sets: list[dict] = []
    sql_lines: list[str] = [
        "-- Kokoro measured segments (generated by scripts/kokoro-render/render_listening.py).",
        "-- Idempotent: re-running the UPDATE for a set overwrites its segments JSONB.",
        "-- audioUrl values are INTERNAL storage URLs (Blob/S3) -- never a public/ URL,",
        "-- never sent to clients; the server proxies via /api/audio/listening.",
    ]
    if not args.base_url:
        sql_lines.append("-- WARNING: --base-url was not given. Replace __BLOB_BASE_URL__ "
                         "with the real internal base URL after uploading the MP3s.")
    skipped_sets = 0

    for entry in sets:
        set_id = entry["setId"]
        zone = entry["zone"]
        part = entry.get("part", "")
        title = entry.get("title", "")
        script = entry["script"]
        q_count = int(entry["questionCount"])
        voice = entry.get("voice") or voices[zone]

        # TOEIC Part 1 scripts are Chinese photo descriptions -- Kokoro-82M is
        # English-only. Never render them with an English voice.
        if cjk_ratio(script) > 0.5:
            print(f"SKIP {set_id} [{zone} P{part}] {title!r}: script is "
                  f"mostly Chinese (CJK ratio {cjk_ratio(script):.2f}); "
                  "needs a Mandarin voice or a translated script -- see README §6.")
            skipped_sets += 1
            continue

        chunks = split_script_into_segments(script, q_count)
        segments: list[dict] = []
        dropped_all: list[str] = []
        cursor = 0.0
        for q_index, chunk in enumerate(chunks):
            clean_text, dropped = clean_for_tts(chunk)
            dropped_all.extend(dropped)
            if not clean_text:
                print(f"  WARN set {set_id} q{q_index}: segment empty after cleaning; "
                      f"kept original chunk.")
                clean_text = chunk
            fname = segment_filename(set_id, q_index)
            mp3_path = out_dir / fname
            duration: float | None = None
            if mp3_path.exists() and not args.force and not args.dry_run:
                duration = ffprobe_duration_sec(mp3_path)
                print(f"  reuse {fname} q{q_index} ({duration:.2f}s)")
            elif args.dry_run:
                duration = None
            else:
                wav_path = out_dir / f".tmp-{fname}.wav"
                renderer.render_wav(clean_text, voice, wav_path)
                wav_to_mp3(wav_path, mp3_path)
                wav_path.unlink(missing_ok=True)
                duration = ffprobe_duration_sec(mp3_path)
                size = mp3_path.stat().st_size
                print(f"  rendered {fname} q{q_index} ({duration:.2f}s, {size/1024:.0f} KB)")
            if duration is None:
                start, end = cursor, cursor  # dry-run: unknown, filled on real run
                segments.append({
                    "qIndex": q_index, "text": clean_text, "filename": fname,
                    "durationSec": None, "startSec": None, "endSec": None,
                    "chars": len(clean_text),
                })
            else:
                start = round(cursor, 2)
                end = round(cursor + duration, 2)
                segments.append({
                    "qIndex": q_index, "text": clean_text, "filename": fname,
                    "durationSec": round(duration, 2), "startSec": start,
                    "endSec": end, "chars": len(clean_text),
                })
                cursor = end
        total_sec = round(cursor, 2)
        size_total = sum((out_dir / s["filename"]).stat().st_size
                         for s in segments
                         if (out_dir / s["filename"]).exists())
        manifest_sets.append({
            "setId": set_id, "zone": zone, "part": part, "title": title,
            "voice": voice, "questionCount": q_count, "totalSec": total_sec,
            "totalSizeBytes": size_total, "droppedLines": dropped_all,
            "segments": segments,
        })
        # SQL: measured segments, estimated=false. audioUrl is internal only.
        db_segments = []
        for s in segments:
            base = args.base_url.rstrip("/") if args.base_url else "__BLOB_BASE_URL__"
            db_segments.append({
                "qIndex": s["qIndex"], "text": s["text"],
                "startSec": s["startSec"], "endSec": s["endSec"],
                "audioUrl": f"{base}/{s['filename']}",
                "audioObjectId": s["filename"][:-4],  # stem, e.g. seg_<uuid>
                "estimated": False,
            })
        sql_json = json.dumps(db_segments, ensure_ascii=False).replace("'", "''")
        sql_lines.append(
            f"UPDATE \"listening_sets\" SET \"segments\" = '{sql_json}'::jsonb "
            f"WHERE \"id\" = '{set_id}';  -- {zone} P{part} {title}"
        )
        print(f"SET {set_id} [{zone} P{part}] {title!r}: {q_count} segments, "
              f"total {total_sec:.2f}s, voice {voice}"
              + (f", dropped {len(dropped_all)} CJK/header line(s)" if dropped_all else ""))

    manifest = {
        "generatedBy": "scripts/kokoro-render/render_listening.py",
        "voices": voices, "speed": args.speed,
        "outputDir": str(out_dir), "skippedSets": skipped_sets,
        "sets": manifest_sets,
    }
    if not args.dry_run:
        manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2),
                                 encoding="utf-8")
        sql_path.write_text("\n".join(sql_lines) + "\n", encoding="utf-8")
        print(f"\nManifest: {manifest_path}")
        print(f"SQL:      {sql_path}")
        total_all = sum(s["totalSec"] for s in manifest_sets)
        size_all = sum(s["totalSizeBytes"] for s in manifest_sets)
        print(f"Rendered {len(manifest_sets)} sets, "
              f"{sum(len(s['segments']) for s in manifest_sets)} segments, "
              f"{total_all:.1f}s total, {size_all/1024:.0f} KB total. "
              f"Skipped {skipped_sets} set(s).")
    else:
        print("\n(dry run -- no audio rendered, no manifest/SQL written)")
        for s in manifest_sets:
            for seg in s["segments"]:
                print(f"  {s['zone']} P{s['part']} q{seg['qIndex']}: "
                      f"{seg['chars']} chars: {seg['text'][:80]}...")
    return 0


if __name__ == "__main__":
    sys.exit(main())
