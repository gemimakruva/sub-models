#!/usr/bin/env bash
set -u
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$DIR/.." && pwd)"
source "$DIR/lib.sh"
INSTALL="$ROOT/install.sh"

FAKE_HOME="$(mktemp -d)"
out="$(HOME="$FAKE_HOME" CLAUDE_HOME="$FAKE_HOME/.claude" bash "$INSTALL" 2>&1)"; st=$?
assert_status 0 "$st" "install exits 0"

# Skill symlinked into place
assert_eq "true" "$([ -L "$FAKE_HOME/.claude/skills/sub-models" ] || [ -e "$FAKE_HOME/.claude/skills/sub-models/SKILL.md" ] && echo true || echo false)" "skill installed"
# At least one wrapper present on the install bin path
assert_eq "true" "$([ -e "$FAKE_HOME/.claude/bin/qwen-ask" ] && echo true || echo false)" "wrapper installed"
finish
