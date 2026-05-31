# Usage & Troubleshooting

## Delegating

Tell Claude, in a session, e.g.:

- `delegasikan ke qwen: ringkas isi file ini` (Claude reads the file, sends text)
- `pakai gemini untuk terjemahkan paragraf ini ke Inggris`
- `offload to kimi: jelaskan perbedaan A dan B`

Under the hood Claude runs:

```bash
bash skills/sub-models/router.sh <model> "<task>"
```

## Direct CLI (without Claude)

```bash
echo "ringkas ini" | bash skills/sub-models/router.sh qwen
qwen-ask --turbo "halo"     # call a wrapper directly
```

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| `unknown model 'x'` | Run `/sub-models` to see valid names, or check config.json |
| `wrapper 'x-ask' not found on PATH` | Run `./install.sh`; add `~/.claude/bin` to PATH |
| `QWEN_API_KEY not set` | `export QWEN_API_KEY=...` or add to `~/.claude/settings.json` |
| Gemini auth error | Set `GEMINI_API_KEY` or run `gemini-oauth-setup` |
