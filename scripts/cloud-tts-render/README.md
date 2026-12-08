# Cloud TTS renderer (Google Chirp 3: HD)

Render StudyNova listening scripts to MP3 **via Google Cloud Text-to-Speech**,
instead of a local Kokoro CPU run. Wei decided 2026-12-07 to try cloud
first: rendering all 48 sets with Kokoro on this VM would take ~4 hours,
while the same text renders in minutes over the Cloud TTS API, with a
warmer voice.

This folder mirrors `scripts/kokoro-render/` exactly: same input JSON
(from `scripts/kokoro-render/export_scripts.py`), same per-question
segmentation rules as `src/lib/listening-sync.ts`, same opaque
`seg_<uuid>.mp3` filenames (deterministic, so a cloud render of a set
replaces its Kokoro MP3s 1:1), same `manifest.json` + `segments.sql`
format. The server cannot tell which renderer produced a set.

## 0. Status (2026-12-07)

- **No Google Cloud TTS key exists yet** in this repo or VM environment
  (checked: no `.env*` file, no `GOOGLE_CLOUD_TTS_API_KEY` env var, no
  service-account credentials, no repo references). **Wei needs to provide
  the key** — see §1. Until then, `--dry-run` is the only runnable mode.
- TOEIC Part 1 (6 sets) was rewritten to original English photo-description
  scripts on 2026-12-07, so it is now renderable by either renderer.
  The 6 sets are ~1,150 words (~7,000 characters) — a tiny trial run.
- The 3 Kokoro sample sets already rendered stay valid; they are not
  re-rendered here.

## 1. Get a key (Wei — about 10 minutes, one time)

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
   and create (or pick) a project. New projects get a free-trial credit.
2. Enable the **Cloud Text-to-Speech API** for the project
   (APIs & Services → Library → search "Cloud Text-to-Speech API" → Enable).
3. Create an **API key** (APIs & Services → Credentials → Create Credentials
   → API key). Restrict it to the Cloud Text-to-Speech API if you like.
4. Check the free tier on the
   [Cloud Text-to-Speech pricing page](https://cloud.google.com/text-to-speech/pricing):
   Chirp 3: HD has historically included the first 1M characters free per
   month for new projects, then ~$30 per 1M characters — **verify the
   current numbers on that page before a big run**. A 60-minute speaking
   session is ~12,000 characters (~$0.36 at $30/1M).
5. Put the key in the environment on the rendering machine only:
   `export GOOGLE_CLOUD_TTS_API_KEY='...'`
   Never commit it, never paste it into the repo, never put it in the
   browser or the deployed app — it is only for this offline render step.

## 2. Trial run — 1 set first (minimal steps)

```bash
cd scripts/cloud-tts-render
# 0. Verify the key works and the voices exist (no audio, no charge):
python render_cloud.py --input input/toeic-p1.json --check-voices
# 1. Export the 6 rewritten TOEIC Part 1 sets:
cd ../kokoro-render
python export_scripts.py --only be775fb6-e039-401b-b780-c59f4033b5f1 2ba32fec-842e-42c4-b5ee-dd82931c6b0f a79a182d-34e3-48d9-817c-c8b8e02843f8 34502df5-c73c-45d6-af35-03aeab186ecf 5c09a5cd-5894-48f4-8a89-e9f823b3fd3a 3dd0fc00-7a76-40aa-8aeb-5bd29ce08503 --out ../cloud-tts-render/input/toeic-p1.json
cd ../cloud-tts-render
# 2. Plan only, no API calls (works without a key):
python render_cloud.py --input input/toeic-p1.json --dry-run
# 3. Render just the first set (smoke test, ~1,150 chars total for all 6):
python render_cloud.py --input input/toeic-p1.json --limit-sets 1
# 4. Render all 6:
python render_cloud.py --input input/toeic-p1.json
# 5. Upload output/*.mp3 to Vercel Blob (private), then re-run with the real base URL:
python render_cloud.py --input input/toeic-p1.json --base-url https://<blob-host>
# 6. Run output/segments.sql in Neon. Then merge output/*.mp3 + manifest +
#    segments.sql into ~/workspace/proactivity/ielts-toeic-phase1-check/kokoro-samples/
#    (same layout as the Kokoro samples).
```

## 3. Voices

| Zone | Language | Default voice | Why |
|---|---|---|---|
| IELTS | en-GB | `en-GB-Chirp3-HD-Aoede` | British female; closest Chirp 3: HD match to Kokoro `bf_emma`. |
| TOEIC | en-US | `en-US-Chirp3-HD-Charon` | American male; warm male counterpart to Kokoro `af_heart`. |

Chirp 3: HD voice names follow `{languageCode}-Chirp3-HD-{Voice}`.
Other natural options: `en-GB-Chirp3-HD-Kore` / `-Leda` (female),
`en-US-Chirp3-HD-Aoede` / `-Kore` (female), `en-US-Chirp3-HD-Fenrir` /
`-Orus` / `-Puck` (male). Change with `--voice-ielts` / `--voice-toeic`
or per set in the JSON. If a voice name is rejected (HTTP 400), run
`--check-voices` to see what exists for your project/region.

## 4. What the script does

- Splits each script into one segment per question (same rules as
  `src/lib/listening-sync.ts` and the Kokoro renderer), strips speaker
  labels, drops CJK-majority lines, protects abbreviations
  (`Mr.`/`Ms.`/`Dr.` …) so no segment starts with a fragment like `Lin.`
- One `text:synthesize` call per segment (plain text only — Chirp 3: HD
  takes no SSML), MP3 bytes straight to `seg_<uuid>.mp3`.
- Measures every MP3 with ffprobe and builds the back-to-back timeline
  (`startSec`/`endSec` from measured durations, `estimated: false`).
- Retries transient 5xx/429 errors (3 attempts, backoff); auth errors
  (401/403) and bad requests (400, e.g. unknown voice) fail fast.
- Counts billable characters and prints an estimated cost (estimate only).

## 5. Upload + write `segments` to the DB

Same as the Kokoro pipeline (see `scripts/kokoro-render/README.md` §4):
upload the MP3s to Vercel Blob **private** (never `public/`), re-run
with `--base-url <blob-host>`, run `segments.sql` in Neon. Clients only
ever receive short-lived `/api/audio/listening` proxy URLs — the Blob
URL and the Google voice name are never shown to users.

## 6. Kokoro fallback

If cloud ever becomes unavailable or too expensive, the Kokoro pipeline
(`scripts/kokoro-render/`) still works and produces byte-identical
filenames and the same manifest/SQL format. IELTS voice there is
`bf_emma`, TOEIC is `af_heart`. Nothing in the app depends on which
renderer produced a set.
