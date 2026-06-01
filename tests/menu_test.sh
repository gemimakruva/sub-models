#!/usr/bin/env bash
set -u
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$DIR/.." && pwd)"
source "$DIR/lib.sh"
MENU="$ROOT/skills/sub-models/menu.sh"

TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
cat > "$TMP/config.json" <<'JSON'
{ "default": "qwen",
  "models": {
    "qwen": { "cmd": "qwen-ask", "args": ["--turbo"], "desc": "Qwen Turbo desc" },
    "gemini": { "cmd": "gemini-ask", "args": ["--flash"], "desc": "Gemini desc" }
  } }
JSON
export SUBMODELS_CONFIG="$TMP/config.json"

# Non-interactive: completes with no stdin and exits 0.
out="$(bash "$MENU" </dev/null)"; st=$?
assert_status 0 "$st" "menu exits 0 non-interactively"
assert_contains "$out" "qwen" "menu lists qwen"
assert_contains "$out" "gemini" "menu lists gemini"
assert_contains "$out" "Qwen Turbo desc" "menu shows descriptions"
assert_contains "$out" "delegasikan ke" "menu shows delegation hint"

finish
