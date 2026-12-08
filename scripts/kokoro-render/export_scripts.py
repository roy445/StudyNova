#!/usr/bin/env python3
"""
Export listening scripts from the seed SQL into the JSON input that
render_listening.py consumes.

Reads drizzle/0148_ielts_listening_sets.sql and
drizzle/0149_toeic_listening_sets.sql (the source of truth for the scripts),
counts questions per set from the listening_questions INSERTs in the same
files, and writes:
    {"setId", "zone", "part", "title", "script", "questionCount"}

Usage:
  python export_scripts.py                       # writes input/all_sets.json
  python export_scripts.py --out input/all_sets.json
  python export_scripts.py --zone ielts          # IELTS only
  python export_scripts.py --only <uuid> ...     # specific set ids

To export from the LIVE database instead (after sets were edited in admin),
use psql instead -- see README.md section (b):
  psql "$DATABASE_URL" -c "SELECT json_agg(...) ..." > input/all_sets.json
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from collections import Counter
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]  # repo root (script lives in scripts/kokoro-render/)
SEED_FILES = [
    REPO / "drizzle" / "0148_ielts_listening_sets.sql",
    REPO / "drizzle" / "0149_toeic_listening_sets.sql",
]


def parse_sql_strings(s: str) -> list[str]:
    """Extract single-quoted SQL string literals in order ('' = escaped ')."""
    out, i, n = [], 0, len(s)
    while i < n:
        if s[i] == "'":
            j, buf = i + 1, []
            while j < n:
                if s[j] == "'":
                    if j + 1 < n and s[j + 1] == "'":
                        buf.append("'")
                        j += 2
                    else:
                        j += 1
                        break
                else:
                    buf.append(s[j])
                    j += 1
            out.append("".join(buf))
            i = j
        else:
            i += 1
    return out


def _scan_values_tuple(text: str, start: int) -> str:
    """Return the text inside the VALUES (...) tuple starting at the '('
    at `start`, tracking single-quoted literals ('' = escaped quote) so
    parens inside strings never affect depth."""
    assert text[start] == "("
    i, depth = start + 1, 1
    in_str = False
    while i < len(text) and depth > 0:
        c = text[i]
        if in_str:
            if c == "'":
                if i + 1 < len(text) and text[i + 1] == "'":
                    i += 2
                    continue
                in_str = False
            i += 1
            continue
        if c == "'":
            in_str = True
        elif c == "(":
            depth += 1
        elif c == ")":
            depth -= 1
            if depth == 0:
                return text[start + 1:i]
        i += 1
    raise ValueError("unterminated VALUES tuple")


def extract_sets() -> list[dict]:
    """Parse listening_sets INSERTs (single- and multi-line forms)."""
    sets: list[dict] = []
    for path in SEED_FILES:
        text = path.read_text(encoding="utf-8")
        for m in re.finditer(r'INSERT INTO "?listening_sets"?\s*\([^)]*\)\s*VALUES\s*\(', text):
            tup = _scan_values_tuple(text, m.end() - 1)
            vals = parse_sql_strings(tup)
            # VALUES order: id, zone, part, title, script, audio_url,
            # difficulty, sort_order (bare integer, NOT a quoted literal,
            # so vals has 7 entries and sort_order is parsed separately).
            sort_m = re.search(r",\s*(\d+)\s*$", tup)
            assert sort_m, f"no sort_order in tuple: {tup[:80]!r}"
            sets.append({
                "setId": vals[0], "zone": vals[1], "part": vals[2],
                "title": vals[3], "script": vals[4],
                "sort_order": int(sort_m.group(1)),
            })
    return sets


def count_questions() -> Counter:
    """Count questions per set (IELTS: literal set_id; TOEIC: zone/part/sort)."""
    counts: Counter = Counter()
    for path in SEED_FILES:
        text = path.read_text(encoding="utf-8")
        for m in re.finditer(
            r'INSERT INTO "?listening_questions"?[\s\S]{0,400}?'
            r'VALUES \(\'[0-9a-f-]{36}\', \'([0-9a-f-]{36})\'', text):
            counts[m.group(1)] += 1
        for m in re.finditer(
            r"FROM listening_sets WHERE zone = 'toeic' AND part = '(\d+)' "
            r"AND sort_order = (\d+)", text):
            counts[("toeic", m.group(1), int(m.group(2)))] += 1
    return counts


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--out", default="input/all_sets.json")
    ap.add_argument("--zone", choices=["ielts", "toeic"], default=None)
    ap.add_argument("--only", nargs="*", default=None, help="Set UUIDs to keep")
    args = ap.parse_args()

    sets = extract_sets()
    counts = count_questions()
    for s in sets:
        if s["zone"] == "ielts":
            s["questionCount"] = counts.get(s["setId"], 0)
        else:
            s["questionCount"] = counts.get(("toeic", s["part"], s["sort_order"]), 0)
        del s["sort_order"]
    if args.zone:
        sets = [s for s in sets if s["zone"] == args.zone]
    if args.only:
        keep = set(args.only)
        sets = [s for s in sets if s["setId"] in keep]
    missing = [s["setId"] for s in sets if not s["questionCount"]]
    if missing:
        print(f"WARNING: {len(missing)} set(s) with 0 questions found: {missing}",
              file=sys.stderr)

    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(sets, ensure_ascii=False, indent=2), encoding="utf-8")
    total_q = sum(s["questionCount"] for s in sets)
    total_chars = sum(len(s["script"]) for s in sets)
    print(f"Wrote {len(sets)} sets, {total_q} segments total, "
          f"{total_chars} chars -> {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
