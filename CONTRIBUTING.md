# Contributing

## Add a new model

1. Make sure a wrapper for the provider exists in `bin/` (or add one — it must
   read its API key from an env var and accept the prompt as args or stdin).
2. Add an entry to `skills/sub-models/config.json`:

   ```json
   "mymodel": { "cmd": "my-ask", "args": ["--flag"], "desc": "short description" }
   ```
3. Add a row to the model table in `README.md`.
4. Run the tests: `bash tests/run.sh`.

## Conventions

- Bash with `set -euo pipefail` where practical; must pass `shellcheck`.
- No hardcoded `/home/<user>/` paths — use `$HOME` or script-relative resolution.
- Never commit secrets. Run `bash tests/secret_scan.sh` before pushing.
- Add or update a `*_test.sh` for any behavior change; tests must not hit live APIs.

## Running checks locally

```bash
shellcheck bin/* skills/sub-models/router.sh install.sh tests/*.sh
bash tests/run.sh
```
