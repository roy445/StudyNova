# Kokoro offline listening renderer

Render StudyNova listening scripts to MP3 **offline, on a local machine**
(this VM or Wei's PC). Nothing here runs on Vercel and nothing here is
part of the deployed app: no npm/pnpm dependency, no server-side TTS.

Why offline: Kokoro-82M needs ~330 MB of weights + torch. That cannot run
on Vercel serverless. The pipeline renders each listening set **per
question** (one MP3 per segment), measures the real duration of every MP3,
and emits the SQL that writes the measured timeline into
`listening_sets.segments` (JSONB). The player then lines up on that exact
timeline (see `src/lib/listening-sync.ts`).

## 0. What you get

| File | Purpose |
| --- | --- |
| `render_listening.py` | The renderer. JSON in -> per-segment MP3s + `manifest.json` + `segments.sql` out. |
| `export_scripts.py` | Builds the JSON input from the seed SQL (`drizzle/0148_*`, `0149_*`). |
| `samples/sample_input.json` | 3 real sets (22 segments) used to prove the pipeline. |
| `input/` | Put exported `all_sets.json` here (git-ignored scratch, not committed). |
| `output/` | Default MP3 output dir (git-ignored scratch, not committed). |

## 1. Install (one time, on the rendering machine)

### Windows (PowerShell)

```powershell
py -3.12 -m venv C:\studynova-kokoro\venv
C:\studynova-kokoro\venv\Scripts\Activate.ps1
pip install torch --index-url https://download.pytorch.org/whl/cpu
pip install kokoro soundfile
ffmpeg -version   # install from https://ffmpeg.org if missing, and add to PATH
```

### macOS (Terminal)

```bash
python3 -m venv ~/studynova-kokoro/venv
source ~/studynova-kokoro/venv/bin/activate
pip install torch --index-url https://download.pytorch.org/whl/cpu
pip install kokoro soundfile
brew install ffmpeg   # if ffprobe/ffmpeg are missing
```

### Linux (this VM / Ubuntu)

```bash
python3 -m venv ~/workspace/kokoro-venv
~/workspace/kokoro-venv/bin/pip install torch --index-url https://download.pytorch.org/whl/cpu
~/workspace/kokoro-venv/bin/pip install kokoro soundfile
sudo apt-get install -y ffmpeg espeak-ng   # espeak-ng only if phonemizer complains
```

Notes:

- **Use the CPU torch wheel.** The default `pip install kokoro` pulls the
  CUDA torch wheel (~800 MB); the CPU wheel is ~170 MB and is all Kokoro
  needs. If a download stalls part-way, `curl` resumes better than pip:
  `curl -L -C - -o torch.whl <wheel-url>` then `pip install ./torch.whl`
  (rename the file to the exact wheel name first).
- **kokoro 0.9.4 needs torch >= 2.6** (its `transformers` dependency
  refuses older torch with `CustomAlbert requires PyTorch >= 2.6`). Do not
  install torch 2.5.
- First run downloads the Kokoro-82M weights (~330 MB) from HuggingFace
  into `~/.cache/huggingface` and a small spaCy model. After that the
  machine renders fully offline.
- Disk: venv + torch + weights ≈ 1.5 GB. RAM: 4 GB is enough; 8 GB is
  comfortable. 4 CPU cores render roughly 2-4x realtime (see §7).

## 2. Export the scripts to JSON

From the seed SQL (source of truth for the scripts):

```bash
cd scripts/kokoro-render
python export_scripts.py --out input/all_sets.json
# IELTS only:  python export_scripts.py --zone ielts --out input/ielts.json
# One set:     python export_scripts.py --only <set-uuid> --out input/one.json
```

Each entry is:

```json
{"setId": "<uuid>", "zone": "ielts", "part": "1", "title": "...",
 "script": "...", "questionCount": 5}
```

`questionCount` comes from the `listening_questions` INSERTs in the same
seed files, so segments line up with the real questions. Optional per-set
`"voice"` overrides the zone default (see §5).

From the **live database** instead (after sets were edited in admin):

```bash
psql "$DATABASE_URL" -t -A -c \
  "SELECT json_agg(json_build_object(
     'setId', s.id, 'zone', s.zone, 'part', s.part, 'title', s.title,
     'script', s.script, 'questionCount', q.n))
   FROM listening_sets s
   JOIN (SELECT set_id, count(*) AS n FROM listening_questions GROUP BY set_id) q
     ON q.set_id = s.id
   WHERE s.audio_url IS NULL;" > input/all_sets.json
```

## 3. Render

```bash
cd scripts/kokoro-render
# All sets (uses input/all_sets.json from step 2):
python render_listening.py --input input/all_sets.json
# Re-render everything, ignoring cached MP3s:
python render_listening.py --input input/all_sets.json --force
# Just the first 2 sets, to smoke-test:
python render_listening.py --input input/all_sets.json --limit-sets 2
# Split plan only, no audio (checks segmentation + cleaning):
python render_listening.py --input input/all_sets.json --dry-run
```

Outputs (default `--output-dir output/`):

- `seg_<uuid>.mp3` — one file per segment. **Opaque names on purpose:**
  the filename contains no zone, set title, or question number, so a
  leaked URL reveals nothing about the content. The uuid is
  deterministic (`uuid5(setId + ":" + qIndex)`), so re-runs map to the
  same filenames and already-rendered segments are skipped (idempotent).
- `manifest.json` — per set: voice, per-segment filename, measured
  `durationSec`, cumulative `startSec`/`endSec`, char counts, dropped lines.
- `segments.sql` — ready-to-run `UPDATE listening_sets SET segments = ...`
  statements, one per set (see §4).

The renderer splits each script with the **same rules** as
`src/lib/listening-sync.ts` `splitScriptIntoSegments` (sentence split,
sentences dealt round-robin as evenly as possible, in order, one segment
per question, qIndex 0..n-1), then measures every MP3 with ffprobe and
accumulates `startSec`/`endSec` back-to-back from the **measured**
durations (`estimated: false`). No estimates anywhere in the output.

Text cleaning (deterministic, logged in the manifest):

- Speaker labels are stripped (`Receptionist: ...`, `Ms. Chen: ...`,
  `Mr. Park: ...`) — otherwise Kokoro would read the name aloud. The
  stored segment `text` is the cleaned text, so transcript and audio
  always match.
- `Conversation N` / `Talk N` headers are stripped.
- Lines that are mostly Chinese are dropped from the audio text
  (Kokoro-82M is English-only). This affects TOEIC Part 2 (one Chinese
  instruction line per set) — see §6.
- Title abbreviations (`Ms.`/`Mr.`/`Mrs.`/`Dr.`) are protected during the
  sentence split so `Ms. Lin:` does not shatter into fragments.

## 4. Upload + write `segments` to the DB

**Recommendation: Vercel Blob (not `public/`).**

- `public/` files get a permanent, guessable public URL. Listening audio
  is paid/plan-gated content; a public URL bypasses every check and can
  be shared freely. **Never put these MP3s in `public/`.**
- Vercel Blob is already the project's file store (StudyNova uploads go
  there), so there is no new vendor, no new secret, and the existing
  `@vercel/blob` token works. Upload with the Blob SDK or the Vercel
  dashboard, **private** (no public access).
- S3 is an equal alternative if the project ever moves off Vercel; the
  pipeline does not care — it only needs the internal base URL.
- The `segments` JSONB stores the **internal** Blob/S3 URL plus
  `audioObjectId` (the `seg_<uuid>` stem). That URL is **never sent to
  clients**: the server resolves it to a short-lived
  `/api/audio/listening?...` proxy URL at request time (see
  `src/lib/listening-sync.ts` — `audioUrl` is a proxy URL, never a file
  URL). Do not put a Blob/S3 URL in any client response.

Flow:

```bash
# 1. Upload every MP3 in output/ to Blob (private). Note the base URL, e.g.
#    https://<blob-host>  (the part before /seg_<uuid>.mp3)
# 2. Re-run the renderer with the real base URL so segments.sql has real URLs:
python render_listening.py --input input/all_sets.json \
  --base-url https://<blob-host>
#    (Without --base-url the SQL contains __BLOB_BASE_URL__ placeholders;
#     replace them with sed before running.)
# 3. Run output/segments.sql in Neon (SQL Editor or psql). It is idempotent:
#    re-running an UPDATE for a set just overwrites that set's segments.
```

What one statement looks like (abridged — real ones carry full texts):

```sql
UPDATE "listening_sets" SET "segments" = '[{"qIndex": 0, "text": "Good morning, welcome to Riverside City Library. How can I help you today? Hi, I would like to join the library, please.", "startSec": 0, "endSec": 12.48, "audioUrl": "https://<blob-host>/seg_xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx.mp3", "audioObjectId": "seg_xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx", "estimated": false}, ...]'::jsonb
WHERE "id" = '4b5af50d-0202-4636-a9e0-a25bc0ecad95';  -- ielts P1 Joining the City Library
```

`segments` stays `NULL` until this runs — the server then keeps using
estimated segments (`estimated: true`, UI shows "同步為預估"). The moment
a set's row is updated, the player uses the measured timeline.

## 5. Voices

| Zone | Language | Default voice | Why |
| --- | --- | --- | --- |
| IELTS | en-GB | `bf_emma` | British female; IELTS audio is British English. |
| TOEIC | en-US | `af_heart` | American female; TOEIC audio is American English. |

Kokoro voice IDs: prefix `a` = American (`af_*` female, `am_*` male),
`b` = British (`bf_*` female, `bm_*` male). The voice prefix must match
its lang code (`a`/`b`) — the renderer enforces this. Alternatives that
sound natural: IELTS `bf_isabella`, `bm_george`, `bm_lewis`; TOEIC
`af_bella`, `af_sarah`, `am_adam`, `am_michael`.

Change the voice:

```bash
python render_listening.py --input input/all_sets.json \
  --voice-ielts bf_isabella --voice-toeic am_adam
```

or per set in the JSON: `{"setId": "...", "voice": "bm_george", ...}`.
Changing a voice changes the audio but **not** the filenames — use
`--force` after a voice change, or the old voice's MP3s will be reused.

## 6. What Kokoro cannot do (known limits)

- **TOEIC Part 1 (6 sets) — RESOLVED 2026-12-07 (Wei chose option (a)).**
  The scripts are now original English photo-description audio text
  (12 sentences per set, 2 per question, in `drizzle/0149_*`), so both
  renderers can read them. Rendering now goes through the cloud pipeline
  (`scripts/cloud-tts-render/`, Google Chirp 3: HD) per Wei's 2026-12-07
  decision; Kokoro remains a working fallback (same filenames/format).
  The `SKIP ... mostly Chinese` guard stays in both renderers as a safety
  net for any future Chinese script — it no longer triggers for Part 1.
- **TOEIC Part 2** scripts start with one Chinese instruction line
  (`請聽問題，選出最適合的回答。`). The renderer drops that line from the
  audio (logged in `manifest.json` → `droppedLines`); the English
  questions render normally.
- **One voice per segment.** Dialogue scripts (`Receptionist:` /
  `Maya:`) are read by a single voice; Kokoro does not do multi-speaker
  dialogue in one pass. Speaker labels are stripped, so it sounds like
  one narrator, not a conversation. Acceptable for practice audio; if Wei
  wants true two-voice dialogue later, render each speaker's lines
  separately and concatenate — the segment timeline still works because
  durations are measured after concatenation.
- **Abbreviation fragments.** `splitScriptSentences` (shared TS logic)
  splits after every `.`, including `Ms.`/`Mr.`. A sentence like
  `Mr. Park: Yes, Ms. Lin. How can I help you?` is dealt as three
  fragments, so one segment can start with a bare `Lin.` — audible as a
  short name fragment. The pipeline mirrors the TS split exactly (the
  timeline must match the server's estimates), so this is fixed upstream
  in `listening-sync.ts` if Wei wants it, not in this script.
- **Numbers and spellings** (`07842 916 305`, `M-A-Y-A`, `RIV 3AB`,
  `£12`) are read by Kokoro's text normaliser; spot-check the samples.
  If a reading sounds wrong, edit the script text (e.g. write the number
  out) and re-render that set with `--force`.

## 7. Size estimate + verified numbers

Full corpus: 48 sets, 318 segments, 63,312 characters total.
Kokoro outputs ≈ 1,000 characters per minute of audio, so ≈ **63 minutes**
of audio. At 96 kbps MP3 that is ≈ **45 MB** total (≈ 0.9 MB per set,
≈ 140 KB per segment). At 128 kbps, ≈ 60 MB. Either fits Blob free tier
easily and costs nothing noticeable to store or serve through the proxy.

### Verified on this VM (2026-12-07)

3 real sets, 22 segments, all rendered from the actual seed-SQL scripts
(`samples/sample_input.json`). Every MP3 was checked with ffprobe
(duration > 0, valid file) and every manifest `startSec`/`endSec` chain
was verified continuous (each segment starts exactly where the previous
one ends; `endSec - startSec == durationSec`).

| Set | Voice | Segments | Total | Size |
| --- | --- | --- | --- | --- |
| IELTS P1 — Joining the City Library (`4b5af50d…`) | `bf_emma` (en-GB) | 5 | 54.97 s | 649 KB |
| IELTS P4 — The History of the Bicycle (`ba05232e…`) | `bf_emma` (en-GB) | 8 | 115.03 s | 1,356 KB |
| TOEIC P3 — 會議改期與訂單 (`77e5c22d…`) | `af_heart` (en-US) | 9 | 99.61 s | 1,177 KB |
| **Total** | | **22** | **269.61 s** | **3,182 KB** |

Per-segment durations (ffprobe, seconds): IELTS P1 —
9.57 / 6.75 / 12.55 / 14.50 / 11.60; IELTS P4 — 11.38 / 16.32 / 14.15 /
17.15 / 13.97 / 14.25 / 9.78 / 18.03; TOEIC P3 — 6.30 / 12.95 / 11.12 /
10.57 / 10.35 / 10.45 / 13.83 / 10.95 / 13.07. Longest segment 18.03 s,
shortest 6.30 s. Sample MP3s, manifest and SQL:
`~/workspace/proactivity/ielts-toeic-phase1-check/kokoro-samples/`
(also copied as reference to `scripts/kokoro-render/output/`).

Render speed on this VM: 22 segments / 269.61 s of audio in ~17 minutes
wall (including ~2 min model load), i.e. ~3.8 s wall per 1 s audio.
Full corpus (≈ 63 min audio) would take ≈ **4 hours** on this VM;
a faster PC (more cores, or a GPU torch build) will be quicker. The
renderer is idempotent, so a full run can be stopped and resumed — done
segments are reused, not re-rendered.

Measured size rate: 3,182 KB / 269.61 s ≈ 11.8 KB/s at 96 kbps, so the
full 48-set corpus (≈ 63 min) is ≈ **45 MB** — the §7 estimate above
holds on real data.

Environment: Python 3.12.3, torch 2.6.0+cpu, kokoro 0.9.4, ffmpeg
present. Install note: plain `pip install kokoro` first failed on this VM
because the 539 MB CUDA torch wheel kept stalling mid-download
(`incomplete-download` at 186.4/539.2 MB); the CPU wheel downloaded
cleanly with `curl -C -` resume. `kokoro 0.9.4` then refused torch 2.5
(`CustomAlbert requires PyTorch >= 2.6`); torch 2.6.0+cpu fixed it.

## 8. License

Kokoro-82M (hexgrad/Kokoro-82M) is **Apache 2.0** — open-weight, free for
commercial use, no attribution required for the weights themselves. The
`kokoro` pip package is also Apache 2.0. The rendered MP3s are StudyNova's
own content (original scripts), so there is no licensing issue serving
them to logged-in users. Keep this note if the pipeline is ever vendored
elsewhere; nothing in the user-facing product mentions Kokoro or any
supplier name — users only ever see the audio player.

## 9. Checklist for Wei (after render)

1. [ ] Upload the MP3s to Vercel Blob (private).
2. [ ] Re-run the renderer with `--base-url <blob-host>` (or sed-replace
       `__BLOB_BASE_URL__` in `segments.sql`).
3. [ ] Run `segments.sql` in Neon SQL Editor (idempotent, safe to re-run).
4. [ ] Open one IELTS set and one TOEIC set in each mode (training /
       exam / relaxed) and check the per-question highlight follows the
       audio; exam mode should auto-advance on the measured boundaries.
5. [x] TOEIC Part 1: decided 2026-12-07 — English script, cloud render
       (§6). Still to do: provide `GOOGLE_CLOUD_TTS_API_KEY`, render the
       6 sets with `scripts/cloud-tts-render/`, upload, run `segments.sql`.
