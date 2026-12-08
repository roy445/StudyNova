#!/usr/bin/env python3
"""
Google Cloud Text-to-Speech (Chirp 3: HD) renderer for StudyNova listening sets.

Same job as scripts/kokoro-render/render_listening.py, but the audio comes
from Google Cloud TTS instead of a local Kokoro CPU run. Wei decided
2026-12-07 to try cloud first: a full Kokoro CPU render of all 48 sets
would take ~4 hours on this VM, while Chirp 3: HD renders the same text
in minutes over the API, with a warmer voice.

Input / output contract is IDENTICAL to the Kokoro pipeline, so the two
renderers are interchangeable:
  * Input:  JSON from scripts/kokoro-render/export_scripts.py
    {"setId", "zone", "part", "title", "script", "questionCount"}
  * Split:  ONE SEGMENT PER QUESTION, with the SAME rules as
    src/lib/listening-sync.ts `splitScriptIntoSegments` (sentence split,
    sentences dealt round-robin as evenly as possible, in order,
    qIndex 0..n-1). The server timeline and the rendered audio therefore
    never diverge, whichever renderer produced the audio.
  * Output: one MP3 per segment, opaque deterministic filename
    seg_<uuid5(setId + ":" + qIndex)>.mp3 (same uuids as Kokoro, so a
    cloud render of a set replaces its Kokoro MP3s 1:1), plus
    manifest.json and segments.sql in the exact Kokoro format
    (measured durations, estimated: false, __BLOB_BASE_URL__ placeholder
    until the MP3s are uploaded to internal storage).

Voices (Chirp 3: HD, name pattern "{languageCode}-Chirp3-HD-{Voice}"):
  * IELTS default: en-GB-Chirp3-HD-Aoede   (British female -- close to the
    Kokoro bf_emma feel; IELTS audio is British English)
  * TOEIC default: en-US-Chirp3-HD-Charon (American male -- TOEIC audio is
    American English; Charon is the male counterpart to af_heart's warmth)
  Change with --voice-ielts / --voice-toeic, or per set in the JSON.
  If a voice name is rejected (HTTP 400), the script fails fast with the
  API's message -- run --check-voices first to verify availability.

Auth: Google Cloud API key, env var GOOGLE_CLOUD_TTS_API_KEY.
  The key is read ONLY from the environment, never from a file and never
  printed or written anywhere. It is used for the REST calls only.
  No key -> the script refuses to render (exit 2) but --dry-run still
  works (split + plan only, no API calls, no key needed), and
  --check-voices reports key validity without rendering anything.

API: POST https://texttospeech.googleapis.com/v1/text:synthesize?key=...
  {"input": {"text": ...},
   "voice": {"languageCode": "en-GB", "name": "en-GB-Chirp3-HD-Aoede"},
   "audioConfig": {"audioEncoding": "MP3"}}
  Response audioContent is base64 MP3. Chirp 3: HD accepts plain text
  only (no SSML); speakingRate is honoured. One request per segment.

Cost: the script counts billable characters and prints them. Chirp 3: HD
  was ~$30 per 1M characters at the last check (a 60-minute speaking
  session is ~12,000 chars, ~$0.36); VERIFY the current price on the
  Google Cloud pricing page before a big run -- the script's dollar
  figure is an ESTIMATE, not a bill. New Google Cloud projects get a
  free trial credit and the first 1M Chirp 3: HD characters per month
  have historically been free; check the free-tier terms for your
  project. The 6 TOEIC Part 1 sets are ~1,150 words (~7,000 chars).

Requirements (rendering machine -- this VM or Wei's PC, NEVER Vercel):
  * Python 3.10+ (stdlib only -- urllib, no new dependencies)
  * ffmpeg + ffprobe on PATH (duration measurement)
  * GOOGLE_CLOUD_TTS_API_KEY with the Cloud Text-to-Speech API enabled
    on the project (see README.md in this folder for how to get one).

Usage:
  python render_cloud.py --input input/toeic-p1.json --dry-run
  python render_cloud.py --input input/toeic-p1.json --check-voices
  python render_cloud.py --input input/toeic-p1.json
  python render_cloud.py --input input/all_sets.json --base-url https://<blob-host>
"""

from __future__ import annotations

import argparse
import base64
import json
import os
import re
import subprocess
import sys
import time
import urllib.error
import urllib.request
import uuid
from pathlib import Path

# ---------------------------------------------------------------------------
# Defaults
# ---------------------------------------------------------------------------

DEFAULT_VOICES = {
    "ielts": ("en-GB", "en-GB-Chirp3-HD-Aoede"),
    "toeic": ("en-US", "en-US-Chirp3-HD-Charon"),
}
TTS_ENDPOINT = "https://texttospeech.googleapis.com/v1/text:synthesize"
VOICES_ENDPOINT = "https://texttospeech.googleapis.com/v1/voices"
# Cost estimate only -- verify current pricing before a big run (see docstring).
ESTIMATED_USD_PER_MILLION_CHARS = 30.0

HERE = Path(__file__).resolve().parent
DEFAULT_OUT = HERE / "output"

# ---------------------------------------------------------------------------
# Split logic -- MUST mirror src/lib/listening-sync.ts splitScriptIntoSegments
# and scripts/kokoro-render/render_listening.py exactly.
# ---------------------------------------------------------------------------

SENTENCE_SPLIT_RE = re.compile(r"(?<=[.!?。！？；：])\s+|\n+")
_ABBREV_RE = re.compile(r"\b(Mr|Ms|Mrs|Dr|Prof|Sr|Jr|St|Mt|vs|etc|e\.g|i\.e|p\.m|a\.m)\.")
_INITIAL_RE = re.compile(r"\b([A-Z])\.(?=\s+[A-Z]\.)")

def split_script_sentences(script: str) -> list[str]:
    guarded = _ABBREV_RE.sub(lambda m: m.group(0)[:-1] + "\ue000", script)
    guarded = _INITIAL_RE.sub(lambda m: m.group(1) + "\ue000", guarded)
    return [s.replace("\ue000", ".").strip() for s in SENTENCE_SPLIT_RE.split(guarded) if s.strip()]

def split_script_into_segments(script: str, question_count: int) -> list[str]:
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
# Text pre-processing for TTS (same as the Kokoro renderer)
# ---------------------------------------------------------------------------

CJK_RE = re.compile(r"[\u4e00-\u9fff]")
HEADER_PHRASE_RE = re.compile(r"\b(?:Conversation|Talk)\s+\d+\b\.?\s*", re.IGNORECASE)
TITLE_PREFIX_RE = re.compile(r"\b(?:Ms|Mr|Mrs|Dr)\.\s+(?=[A-Z][A-Za-z]+:)")
SPEAKER_LABEL_RE = re.compile(r"(^|[.!?]\s+)([A-Z][A-Za-z]{1,20}):\s+")

def cjk_ratio(text: str) -> float:
    if not text:
        return 0.0
    return len(CJK_RE.findall(text)) / len(text)

def clean_for_tts(text: str) -> tuple[str, list[str]]:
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
    for m in HEADER_PHRASE_RE.finditer(cleaned):
        dropped.append(f"header: {m.group(0).strip()}")
    cleaned = HEADER_PHRASE_RE.sub("", cleaned)
    cleaned = cleaned.replace("\x00", ". ")
    cleaned = TITLE_PREFIX_RE.sub("", cleaned)
    cleaned = SPEAKER_LABEL_RE.sub(r"\1", cleaned)
    cleaned = re.sub(r"\s+", " ", cleaned).strip()
    return cleaned, dropped

def segment_filename(set_id: str, q_index: int) -> str:
    return f"seg_{uuid.uuid5(uuid.NAMESPACE_URL, f'{set_id}:{q_index}')}.mp3"

# ---------------------------------------------------------------------------
# Google Cloud TTS client (REST, API key from env only)
# ---------------------------------------------------------------------------

class CloudTts:
    def __init__(self, api_key: str):
        self.api_key = api_key

    def _post(self, url: str, payload: dict, timeout: int = 120) -> dict:
        data = json.dumps(payload).encode("utf-8")
        req = urllib.request.Request(url, data=data, headers={"Content-Type": "application/json"}, method="POST")
        try:
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                return json.loads(resp.read().decode("utf-8"))
        except urllib.error.HTTPError as e:
            body = e.read().decode("utf-8", "replace")[:500]
            raise RuntimeError(f"Google TTS HTTP {e.code}: {body}") from e

    def check_voices(self) -> list[str]:
        """List available voices; used to verify the key + voice names."""
        url = f"{VOICES_ENDPOINT}?key={self.api_key}"
        with urllib.request.urlopen(url, timeout=60) as resp:
            data = json.loads(resp.read().decode("utf-8"))
        return [v["name"] for v in data.get("voices", [])]

    def synthesize(self, text: str, language_code: str, voice_name: str, speaking_rate: float = 1.0) -> bytes:
        payload = {
            "input": {"text": text},
            "voice": {"languageCode": language_code, "name": voice_name},
            "audioConfig": {"audioEncoding": "MP3", "speakingRate": speaking_rate},
        }
        last_exc: Exception | None = None
        for attempt in range(3):
            try:
                resp = self._post(f"{TTS_ENDPOINT}?key={self.api_key}", payload)
                audio_b64 = resp.get("audioContent")
                if not audio_b64:
                    raise RuntimeError(f"Google TTS returned no audioContent: {str(resp)[:300]}")
                return base64.b64decode(audio_b64)
            except RuntimeError as e:
                last_exc = e
                if "HTTP 400" in str(e) or "HTTP 401" in str(e) or "HTTP 403" in str(e):
                    raise  # auth / bad request: retrying will not help
                time.sleep(2 ** attempt)
        raise RuntimeError(f"Google TTS failed after 3 attempts: {last_exc}")

def ffprobe_duration_sec(path: Path) -> float:
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration",
         "-of", "default=noprint_wrappers=1:nokey=1", str(path)],
        capture_output=True, text=True, check=True,
    )
    return float(out.stdout.strip())

def load_input(path: Path) -> list[dict]:
    data = json.loads(path.read_text(encoding="utf-8"))
    if isinstance(data, dict):
        data = data.get("sets", [])
    return data

# ---------------------------------------------------------------------------
# Main pipeline
# ---------------------------------------------------------------------------

def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--input", required=True, help="JSON input file (see export_scripts.py)")
    ap.add_argument("--output-dir", default=str(DEFAULT_OUT), help="MP3 output dir")
    ap.add_argument("--voice-ielts", default=DEFAULT_VOICES["ielts"][1])
    ap.add_argument("--voice-toeic", default=DEFAULT_VOICES["toeic"][1])
    ap.add_argument("--speaking-rate", type=float, default=1.0)
    ap.add_argument("--force", action="store_true", help="Re-render existing MP3s")
    ap.add_argument("--dry-run", action="store_true",
                    help="Split + plan only, no API calls, no key needed")
    ap.add_argument("--check-voices", action="store_true",
                    help="Verify the API key and that the default voices exist, then exit")
    ap.add_argument("--limit-sets", type=int, default=0, help="Render only first N sets")
    ap.add_argument("--base-url", default="",
                    help="Internal storage base URL for audioUrl in segments.sql, "
                         "e.g. https://<blob-host>. If empty, __BLOB_BASE_URL__ placeholder.")
    ap.add_argument("--manifest", default="", help="Manifest JSON path (default: <output-dir>/manifest.json)")
    ap.add_argument("--sql-out", default="", help="SQL path (default: <output-dir>/segments.sql)")
    args = ap.parse_args()

    out_dir = Path(args.output_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    manifest_path = Path(args.manifest) if args.manifest else out_dir / "manifest.json"
    sql_path = Path(args.sql_out) if args.sql_out else out_dir / "segments.sql"
    voices = {"ielts": args.voice_ielts, "toeic": args.voice_toeic}
    lang_codes = {"ielts": DEFAULT_VOICES["ielts"][0], "toeic": DEFAULT_VOICES["toeic"][0]}
    # A --voice-* override in another locale keeps its own language code.
    for zone, v in voices.items():
        lang_codes[zone] = v.rsplit("-Chirp3-HD-", 1)[0] if "-Chirp3-HD-" in v else lang_codes[zone]

    api_key = os.environ.get("GOOGLE_CLOUD_TTS_API_KEY", "")
    if args.check_voices:
        if not api_key:
            print("ERROR: GOOGLE_CLOUD_TTS_API_KEY is not set -- cannot check voices.", file=sys.stderr)
            return 2
        client = CloudTts(api_key)
        try:
            names = client.check_voices()
        except Exception as e:
            print(f"ERROR: voice check failed: {e}", file=sys.stderr)
            return 2
        for zone, voice in voices.items():
            print(f"{zone}: {voice} -> {'AVAILABLE' if voice in names else 'NOT FOUND (pick another --voice-' + zone + ')'}")
        print(f"Key OK ({len(names)} voices listed).")
        return 0
    if not args.dry_run and not api_key:
        print("ERROR: GOOGLE_CLOUD_TTS_API_KEY is not set.\n"
              "  Get one (see README.md in this folder), then:\n"
              "    export GOOGLE_CLOUD_TTS_API_KEY='...'\n"
              "    python render_cloud.py --input <file> --check-voices\n"
              "  --dry-run works without a key.", file=sys.stderr)
        return 2

    sets = load_input(Path(args.input))
    if args.limit_sets:
        sets = sets[: args.limit_sets]
    print(f"Sets to process: {len(sets)}")

    client = None if args.dry_run else CloudTts(api_key)
    manifest_sets: list[dict] = []
    sql_lines: list[str] = [
        "-- Cloud TTS (Chirp 3: HD) measured segments (generated by scripts/cloud-tts-render/render_cloud.py).",
        "-- Idempotent: re-running the UPDATE for a set overwrites its segments JSONB.",
        "-- audioUrl values are INTERNAL storage URLs (Blob/S3) -- never a public/ URL,",
        "-- never sent to clients; the server proxies via /api/audio/listening.",
    ]
    if not args.base_url:
        sql_lines.append("-- WARNING: --base-url was not given. Replace __BLOB_BASE_URL__ "
                         "with the real internal base URL after uploading the MP3s.")
    skipped_sets = 0
    total_chars = 0

    for entry in sets:
        set_id = entry["setId"]
        zone = entry["zone"]
        part = entry.get("part", "")
        title = entry.get("title", "")
        script = entry["script"]
        q_count = int(entry["questionCount"])
        voice = entry.get("voice") or voices[zone]

        if cjk_ratio(script) > 0.5:
            print(f"SKIP {set_id} [{zone} P{part}] {title!r}: script is "
                  f"mostly Chinese (CJK ratio {cjk_ratio(script):.2f}); "
                  "translate the script first -- see README.")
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
                print(f"  WARN set {set_id} q{q_index}: segment empty after cleaning; kept original chunk.")
                clean_text = chunk
            total_chars += len(clean_text)
            fname = segment_filename(set_id, q_index)
            mp3_path = out_dir / fname
            duration: float | None = None
            if mp3_path.exists() and not args.force and not args.dry_run:
                duration = ffprobe_duration_sec(mp3_path)
                print(f"  reuse {fname} q{q_index} ({duration:.2f}s)")
            elif args.dry_run:
                duration = None
            else:
                assert client is not None
                audio = client.synthesize(clean_text, lang_codes[zone], voice, args.speaking_rate)
                mp3_path.write_bytes(audio)
                duration = ffprobe_duration_sec(mp3_path)
                size = mp3_path.stat().st_size
                print(f"  rendered {fname} q{q_index} ({duration:.2f}s, {size/1024:.0f} KB)")
            if duration is None:
                start, end = cursor, cursor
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
        db_segments = []
        for s in segments:
            base = args.base_url.rstrip("/") if args.base_url else "__BLOB_BASE_URL__"
            db_segments.append({
                "qIndex": s["qIndex"], "text": s["text"],
                "startSec": s["startSec"], "endSec": s["endSec"],
                "audioUrl": f"{base}/{s['filename']}",
                "audioObjectId": s["filename"][:-4],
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
        "generatedBy": "scripts/cloud-tts-render/render_cloud.py",
        "provider": "google-chirp3-hd",
        "voices": voices, "speed": args.speaking_rate,
        "outputDir": str(out_dir), "skippedSets": skipped_sets,
        "totalChars": total_chars,
        "estimatedCostUsd": round(total_chars / 1_000_000 * ESTIMATED_USD_PER_MILLION_CHARS, 2),
        "sets": manifest_sets,
    }
    if not args.dry_run:
        manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2), encoding="utf-8")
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
    print(f"Billable characters: {total_chars} "
          f"(estimated cost ~${total_chars / 1_000_000 * ESTIMATED_USD_PER_MILLION_CHARS:.2f} "
          f"at ${ESTIMATED_USD_PER_MILLION_CHARS:.0f}/1M chars -- ESTIMATE, verify pricing).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
