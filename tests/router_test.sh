#!/usr/bin/env bash
set -u
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$DIR/.." && pwd)"
source "$DIR/lib.sh"
ROUTER="$ROOT/skills/sub-models/router.sh"

# --- sandbox: fake config + fake wrappers on PATH ---
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

cat > "$TMP/config.json" <<'JSON'
{ "default": "qwen",
  "models": {
    "qwen": { "cmd": "qwen-ask", "args": ["--turbo"], "desc": "x" },
    "gemini": { "cmd": "gemini-ask", "args": ["--flash"], "desc": "y" }
  } }
JSON

mkdir -p "$TMP/bin"
# Fake wrapper echoes how it was called so we can assert routing.
cat > "$TMP/bin/qwen-ask" <<'SH'
#!/usr/bin/env bash
echo "QWEN args=[$*]"
SH
cat > "$TMP/bin/gemini-ask" <<'SH'
#!/usr/bin/env bash
echo "GEMINI args=[$*]"
SH
# Fake wrapper that fails, to test exit-code passthrough.
cat > "$TMP/bin/kimi-ask" <<'SH'
#!/usr/bin/env bash
echo "boom" >&2
exit 7
SH
chmod +x "$TMP/bin/"*

export SUBMODELS_CONFIG="$TMP/config.json"
export SUBMODELS_BIN="$TMP/bin"

# 1. routes to qwen with its flags + task as last arg
out="$(bash "$ROUTER" qwen "ringkas ini")"
assert_contains "$out" "QWEN args=[--turbo ringkas ini]" "routes qwen with flags and task"

# 2. routes to gemini
out="$(bash "$ROUTER" gemini "halo")"
assert_contains "$out" "GEMINI args=[--flash halo]" "routes gemini"

# 3. task via stdin when no task arg
out="$(printf 'from stdin' | bash "$ROUTER" qwen)"
assert_contains "$out" "QWEN args=[--turbo from stdin]" "reads task from stdin"

# 3b. arg (instruction) + stdin (content): combine, never drop stdin
out="$(printf 'CONTENT_BODY' | bash "$ROUTER" qwen "INSTRUCTION_HEAD")"
assert_contains "$out" "INSTRUCTION_HEAD" "arg+stdin keeps the instruction arg"
assert_contains "$out" "CONTENT_BODY" "arg+stdin keeps stdin content (not dropped)"

# 4. unknown model -> exit 2, lists available
out="$(bash "$ROUTER" nope "x" 2>&1)"; st=$?
assert_status 2 "$st" "unknown model exits 2"
assert_contains "$out" "qwen" "unknown model lists available names"

# 5. wrapper failure -> propagates non-zero exit
cat > "$TMP/config.json" <<'JSON'
{ "default": "qwen", "models": { "kimi": { "cmd": "kimi-ask", "args": [], "desc": "z" } } }
JSON
bash "$ROUTER" kimi "x" >/dev/null 2>&1; st=$?
assert_status 7 "$st" "propagates wrapper exit code"

finish
