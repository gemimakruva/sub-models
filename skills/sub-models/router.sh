#!/usr/bin/env bash
# sub-models router — delegate a task to a cheaper LLM wrapper.
# Usage: router.sh <model> [task...]    (task may also come from stdin)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="${SUBMODELS_CONFIG:-$SCRIPT_DIR/config.json}"

# Resolve the wrapper bin dir. Tests/callers may set SUBMODELS_BIN to shim it;
# otherwise fall back to the repo-relative bin/ (skills/sub-models -> ../../bin),
# which resolves correctly even when this skill is installed via symlink.
if [ -z "${SUBMODELS_BIN:-}" ] && [ -d "$SCRIPT_DIR/../../bin" ]; then
  SUBMODELS_BIN="$(cd "$SCRIPT_DIR/../../bin" && pwd)"
fi
if [ -n "${SUBMODELS_BIN:-}" ]; then
  PATH="$SUBMODELS_BIN:$PATH"
fi

die() { echo "❌ $*" >&2; exit 2; }

[ -f "$CONFIG" ] || die "config not found: $CONFIG"

MODEL="${1:-}"
[ -n "$MODEL" ] || die "usage: router.sh <model> [task]"
shift || true

# Task assembly. Read piped stdin only when it is not a terminal AND data is
# actually ready (`read -t 0` probes without consuming, so an inherited but idle
# stdin never makes us block). When BOTH args and piped stdin are present,
# combine them: args are the instruction, stdin is the content. Dropping either
# silently makes the sub-model hallucinate.
STDIN_DATA=""
if [ ! -t 0 ] && read -t 0 2>/dev/null; then
  STDIN_DATA="$(cat)"
fi
if [ "$#" -gt 0 ]; then
  TASK="$*"
  if [ -n "$STDIN_DATA" ]; then
    TASK="$TASK"$'\n'"$STDIN_DATA"
  fi
else
  TASK="$STDIN_DATA"
fi
[ -n "$TASK" ] || die "no task given (pass as args or via stdin)"

# Resolve cmd + args from config via python3.
read_field() {
  python3 - "$CONFIG" "$MODEL" "$1" <<'PY'
import json,sys
cfg,model,field=sys.argv[1],sys.argv[2],sys.argv[3]
d=json.load(open(cfg))
m=d.get("models",{}).get(model)
if m is None:
    print("__MISSING__"); sys.exit(0)
if field=="cmd":
    print(m.get("cmd",""))
elif field=="args":
    print("\n".join(m.get("args",[])))
PY
}

CMD="$(read_field cmd)"
if [ "$CMD" = "__MISSING__" ] || [ -z "$CMD" ]; then
  AVAIL="$(python3 -c "import json;print(', '.join(json.load(open('$CONFIG')).get('models',{})))")"
  die "unknown model '$MODEL'. Available: $AVAIL"
fi

# Build args array.
mapfile -t ARGS < <(read_field args)

command -v "$CMD" >/dev/null 2>&1 || die "wrapper '$CMD' not found on PATH"

# Run wrapper; pass flags then task. Exit code propagates.
exec "$CMD" "${ARGS[@]}" "$TASK"
