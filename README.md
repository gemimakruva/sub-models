# sub-models — Multi-LLM Delegation Sub-Agent for Claude Code

Save tokens during a Claude Code session by **delegating subtasks to cheaper
LLMs** (Qwen, Gemini, Kimi, OpenRouter, GPT-4). Claude stays the driver; the
sub-model does a discrete chunk of work and only its result returns to context.

## Why

Summarizing a large file, drafting boilerplate, or a quick factual lookup
doesn't need your most expensive model. Hand it to a cheap one and keep going.

## Install

```bash
git clone <your-repo-url> ~/projects/sub-models
cd ~/projects/sub-models
cp .env.example .env   # then fill in your API keys
./install.sh           # symlinks the skill + wrappers into ~/.claude
```

Add `~/.claude/bin` to your `PATH`, and export the keys from `.env` (or put them
in `~/.claude/settings.json` under `env`).

## Use

- `/sub-models` → show the model menu (no model switch happens).
- Natural language → `delegasikan ke qwen: ringkas file README.md`
  (`pakai gemini untuk ...`, `offload to kimi: ...`).

## Models

| Name | Wrapper | Notes |
|------|---------|-------|
| qwen | qwen-ask --turbo | fast, cheap |
| qwen-plus | qwen-ask --plus | balanced |
| qwen-max | qwen-ask --max | most capable Qwen |
| gemini | gemini-ask --flash | fast, free tier |
| gemini-pro | gemini-ask --pro | complex reasoning |
| kimi | kimi-ask | multilingual |
| gpt4 | gpt4-ask | OpenAI GPT-4 class |
| openrouter | or-ask | any OpenRouter model |

Add a model by editing `skills/sub-models/config.json` — see CONTRIBUTING.md.

## Security

API keys come from environment variables (fallback to
`~/.claude/settings.json`). Real keys are never committed — `.gitignore` blocks
`.env`/`settings.json`, and `tests/secret_scan.sh` scans the tree before upload.

## License

MIT — see [LICENSE](LICENSE).
