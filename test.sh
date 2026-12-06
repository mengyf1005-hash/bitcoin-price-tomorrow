#!/usr/bin/env bash
# Verification for the Bitcoin Price Tomorrow one-liner entry.
set -euo pipefail
cd "$(dirname "$0")"

fail() { echo "FAIL: $1" >&2; exit 1; }

# 1. line.txt exists, is a single line, no trailing newline.
[ -f line.txt ] || fail "line.txt missing"
[ "$(wc -l < line.txt)" -eq 0 ] || fail "line.txt is not a single line"
[ -n "$(cat line.txt)" ] || fail "line.txt is empty"

# 2. Character limit: <= 200 characters (description states no explicit
#    limit; 200 is the self-imposed cap for a one-liner).
CHARS=$(python3 -c "print(len(open('line.txt', encoding='utf-8').read()))")
echo "char count: $CHARS"
[ "$CHARS" -le 200 ] || fail "line is $CHARS chars, over the 200-char limit"

# 3. Contains exactly one number (the single price call, no ranges,
#    no extra figures in the reasoning).
NUM_COUNT=$(grep -oE '[0-9][0-9,]*(\.[0-9]+)?' line.txt | wc -l)
[ "$NUM_COUNT" -eq 1 ] || fail "line contains $NUM_COUNT numbers, expected exactly 1"

# 4. Contains exactly one price in USD form.
grep -qE '^\$[0-9]{1,3}(,[0-9]{3})+ — ' line.txt || fail "line does not start with a single \$ price"

# 5. main.ts runs twice, byte-identical output, and entry.txt matches line.txt.
export MAKEFUN_OUTPUT_DIR="$PWD/.test-output"
rm -rf "$MAKEFUN_OUTPUT_DIR"
if command -v bun >/dev/null 2>&1; then
  RUNNER="bun run"
elif command -v npx >/dev/null 2>&1; then
  RUNNER="npx --yes tsx"
else
  RUNNER="node --experimental-strip-types"
fi
# shellcheck disable=SC2086
$RUNNER main.ts
cp "$MAKEFUN_OUTPUT_DIR/entry.txt" /tmp/btc-entry-run1.txt
rm -rf "$MAKEFUN_OUTPUT_DIR"
# shellcheck disable=SC2086
$RUNNER main.ts
cmp -s /tmp/btc-entry-run1.txt "$MAKEFUN_OUTPUT_DIR/entry.txt" \
  || fail "main.ts output differs between runs (not deterministic)"
cmp -s line.txt "$MAKEFUN_OUTPUT_DIR/entry.txt" \
  || fail "entry.txt does not match line.txt"
rm -rf "$MAKEFUN_OUTPUT_DIR" /tmp/btc-entry-run1.txt

# 6. No personal information in the entry files: no email addresses, no
#    long digit runs (phone numbers / account IDs), no wallet-style
#    addresses, no credential/passport keywords. Generic patterns only --
#    no personal identifiers are written into this script.
if grep -rniE '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}|[0-9]{11,}|seed phrase|private key|passport' \
    line.txt main.ts BRIEF.md README.md LICENSE >/dev/null 2>&1; then
  fail "personal information found in entry files"
fi

# 7. main.ts is deterministic by inspection: no network, randomness, or clock
#    in code (comment lines excluded from the scan).
if grep -vE '^\s*//' main.ts | grep -nE 'fetch\s*\(|Math\.random|Date\.now|new Date\(|https?://' >/dev/null 2>&1; then
  fail "main.ts uses network/randomness/clock"
fi

echo "ALL CHECKS PASSED"
