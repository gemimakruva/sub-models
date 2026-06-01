#!/usr/bin/env bash
# Print the available sub-models from config.json. Non-interactive: no prompts,
# no model switch — just the list. Used by `/sub-models` with no argument.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="${SUBMODELS_CONFIG:-$SCRIPT_DIR/config.json}"
[ -f "$CONFIG" ] || { echo "config not found: $CONFIG" >&2; exit 1; }

python3 - "$CONFIG" <<'PY'
import json, sys
d = json.load(open(sys.argv[1]))
models = d.get("models", {})
print("Available sub-models — delegate with: delegasikan ke <name>: <task>")
print()
width = max((len(k) for k in models), default=4)
for name, m in models.items():
    print(f"  {name.ljust(width)}  {m.get('desc', '')}")
PY
