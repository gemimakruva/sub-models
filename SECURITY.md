# Security Policy

## Reporting a vulnerability

If you find a security issue, please **do not open a public issue**. Instead,
email the maintainer at `gemigede@gmail.com` with:

- a description of the issue and its impact,
- steps to reproduce (or a proof of concept), and
- any suggested fix.

You can expect an initial response within a few days.

## Handling secrets

This project never stores API keys in the repository. Keys are read from
environment variables (falling back to `~/.claude/settings.json`). Before
pushing, run the bundled scanner:

```bash
bash tests/secret_scan.sh
```

CI also runs this scan on every push and pull request. If you ever commit a key
by accident: rotate it immediately at the provider, then scrub it from git
history (`git filter-repo` or BFG) and force-push.

## Scope

The wrappers in `bin/` send your prompts to third-party LLM providers (Alibaba
DashScope, Google, OpenRouter, OpenAI). Do not delegate secrets or sensitive
data you would not want those providers to process.
