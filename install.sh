#!/usr/bin/env bash
# Install sub-models into a Claude Code config dir via symlinks.
set -euo pipefail
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_HOME="${CLAUDE_HOME:-$HOME/.claude}"

echo "Installing sub-models from $SRC into $CLAUDE_HOME"

# Dependency check
for dep in bash python3 curl; do
  command -v "$dep" >/dev/null 2>&1 || { echo "❌ missing dependency: $dep" >&2; exit 1; }
done

mkdir -p "$CLAUDE_HOME/skills" "$CLAUDE_HOME/bin"

# Symlink the skill folder.
ln -sfn "$SRC/skills/sub-models" "$CLAUDE_HOME/skills/sub-models"

# Symlink each wrapper.
for w in "$SRC"/bin/*; do
  ln -sfn "$w" "$CLAUDE_HOME/bin/$(basename "$w")"
done

echo "✅ Installed. Add \$HOME/.claude/bin to PATH if not already, and set API keys (see .env.example)."
