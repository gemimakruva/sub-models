#!/usr/bin/env bash
set -u
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$DIR/.." && pwd)"
source "$DIR/lib.sh"

# No wrapper may hardcode a personal home path.
hits="$(grep -rEl '/home/[a-zA-Z0-9_]+/' "$ROOT/bin" 2>/dev/null || true)"
assert_eq "" "$hits" "no hardcoded /home/<user>/ paths in bin/"

# Each wrapper should reference an env var for its key (not a literal key).
assert_contains "$(cat "$ROOT/bin/qwen-ask")"   "QWEN_API_KEY"       "qwen-ask uses QWEN_API_KEY env"
assert_contains "$(cat "$ROOT/bin/gemini-ask")" "GEMINI_API_KEY"     "gemini-ask uses GEMINI_API_KEY env"

# missing key -> readable error + non-zero (qwen, with no key and no settings)
out="$(QWEN_API_KEY='' HOME="$(mktemp -d)" bash "$ROOT/bin/qwen-ask" "hi" 2>&1)"; st=$?
assert_status 1 "$st" "qwen-ask exits 1 without key"
assert_contains "$out" "QWEN_API_KEY" "qwen-ask error names the missing key"

finish
