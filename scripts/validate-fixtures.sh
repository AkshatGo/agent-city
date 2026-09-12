#!/usr/bin/env bash
# validate-fixtures.sh — sanity-check lead-qualifier fixtures (Phase 6 prep).
#
# This validates STRUCTURE now. It is NOT the unit test for the skill's
# judgment — that requires a live model (Phase 6, after the VPS exists).
#
# What it checks:
#   1. every line is valid JSON with required fields
#   2. every `expected` value is one of the four skill categories
#   3. the set covers all four categories (no category left untested)
#   4. the cross-channel identity pair (lq-011/lq-012) is present
#
# Usage: bash scripts/validate-fixtures.sh

set -euo pipefail

FIXTURES="$(cd "$(dirname "$0")/.." && pwd)/tests/lead-qualifier/fixtures.jsonl"
CATEGORIES='hot warm cold existing'

command -v python3 >/dev/null 2>&1 || { echo "ERROR: python3 required" >&2; exit 1; }
[[ -f "$FIXTURES" ]] || { echo "ERROR: fixtures not found: $FIXTURES" >&2; exit 1; }

python3 - "$FIXTURES" "$CATEGORIES" <<'PYEOF'
import json, sys

path, categories = sys.argv[1], sys.argv[2].split()
rows, errors = [], []

with open(path, encoding="utf-8") as f:
    for lineno, line in enumerate(f, 1):
        line = line.strip()
        if not line:
            continue
        try:
            row = json.loads(line)
        except json.JSONDecodeError as e:
            errors.append(f"line {lineno}: invalid JSON ({e})")
            continue
        missing = [k for k in ("id", "channel", "message", "expected") if not row.get(k)]
        if missing:
            errors.append(f"line {lineno}: missing fields {missing}")
            continue
        if row["expected"] not in categories:
            errors.append(f"line {lineno} ({row['id']}): bad category '{row['expected']}'")
        ids = [r["id"] for r in rows]
        if row["id"] in ids:
            errors.append(f"line {lineno}: duplicate id {row['id']}")
        rows.append(row)

covered = {r["expected"] for r in rows}
for cat in categories:
    if cat not in covered:
        errors.append(f"category '{cat}' has NO fixtures")

ids = {r["id"] for r in rows}
for pair_id in ("lq-011", "lq-012"):
    if pair_id not in ids:
        errors.append(f"cross-channel identity fixture {pair_id} missing")

print(f"fixtures: {len(rows)} | categories covered: {sorted(covered)}")
if errors:
    print("FAILED:")
    for e in errors:
        print(f"  - {e}")
    sys.exit(1)
print("PASS: structure valid, all categories covered, cross-channel pair present")
PYEOF
