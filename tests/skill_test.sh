#!/usr/bin/env bash
set -u
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$DIR/.." && pwd)"
source "$DIR/lib.sh"
SKILL="$ROOT/skills/sub-models/SKILL.md"

assert_eq "true" "$([ -f "$SKILL" ] && echo true || echo false)" "SKILL.md exists"
head -1 "$SKILL" | grep -q '^---$' && fm=true || fm=false
assert_eq "true" "$fm" "starts with YAML frontmatter"
body="$(cat "$SKILL")"
assert_contains "$body" "name: sub-models" "frontmatter name is sub-models"
assert_contains "$body" "router.sh" "documents router.sh invocation"
assert_contains "$body" "model-selector" "documents no-arg menu via model-selector"
assert_contains "$body" "delegasikan" "documents natural-language delegation trigger"
finish
