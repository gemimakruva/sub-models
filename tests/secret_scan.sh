#!/usr/bin/env bash
# Scan a tree for likely secrets. Exit 1 if any found.
# Usage: secret_scan.sh [dir]   (default: repo root)
set -u
TARGET="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"

# Patterns: OpenAI sk- keys, Google AIza keys, OpenRouter sk-or- keys.
PATTERNS='sk-[A-Za-z0-9]{20,}|AIza[0-9A-Za-z_-]{30,}|sk-or-[A-Za-z0-9-]{20,}'

# Exclude obvious non-secret/example files and VCS dirs.
matches="$(grep -rEn "$PATTERNS" "$TARGET" \
  --exclude-dir=.git \
  --exclude='*.example' \
  --exclude='secret_scan*.sh' 2>/dev/null \
  | grep -viE 'your_.*_key_here|placeholder|example' || true)"

if [ -n "$matches" ]; then
  echo "❌ Potential secrets found:" >&2
  echo "$matches" >&2
  exit 1
fi
echo "✅ No secrets detected in $TARGET"
exit 0
