# sub-models skill

Delegation sub-agent for Claude Code. See the repo
[README](../../README.md) for install and the
[design spec](../../docs) for rationale.

- `SKILL.md` — instructions Claude follows.
- `config.json` — model → wrapper map.
- `router.sh` — dispatcher: `router.sh <model> "<task>"`.

This skill never switches Claude's own model; it only delegates subtasks.
