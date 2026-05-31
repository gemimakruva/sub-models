#!/usr/bin/env bash
set -u
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$DIR/.." && pwd)"
source "$DIR/lib.sh"
SCAN="$DIR/secret_scan.sh"

# Clean tree should pass.
clean="$(mktemp -d)"; echo "hello world" > "$clean/a.txt"
bash "$SCAN" "$clean" >/dev/null 2>&1; assert_status 0 "$?" "clean tree passes"

# Tree with a fake key should fail.
dirty="$(mktemp -d)"; echo "key = sk-ABCD1234ABCD1234ABCD1234" > "$dirty/b.txt"
bash "$SCAN" "$dirty" >/dev/null 2>&1; assert_status 1 "$?" "sk- key detected"

# Google API key pattern.
dirty2="$(mktemp -d)"; echo "AIzaSyA1234567890abcdefghijklmnopqrstuv" > "$dirty2/c.txt"
bash "$SCAN" "$dirty2" >/dev/null 2>&1; assert_status 1 "$?" "AIza key detected"

# .env.example placeholders must NOT trip it.
ok="$(mktemp -d)"; printf 'QWEN_API_KEY=your_dashscope_key_here\n' > "$ok/.env.example"
bash "$SCAN" "$ok" >/dev/null 2>&1; assert_status 0 "$?" "placeholder env example passes"

finish
