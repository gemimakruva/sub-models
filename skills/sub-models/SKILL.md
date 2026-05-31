---
name: sub-models
description: Delegate a subtask to a cheaper LLM (Qwen/Gemini/Kimi/OpenRouter/GPT-4) from inside a Claude Code session to save tokens. Use when the user says "delegasikan ke <model>: ...", "pakai qwen/gemini untuk ...", "offload this to <model>", or runs /sub-models with no argument to see the model menu.
---

# /sub-models — Multi-LLM Delegation Sub-Agent

Claude stays the driver. Offload a discrete subtask to a cheaper model and pull
only the result back into context. Good for: summarizing a large file, drafting
boilerplate, a factual lookup, a translation — anything where a cheap model's
output is good enough and would otherwise burn expensive tokens.

The router and config live next to this file.

## Mode A — No argument: show the menu

When invoked as `/sub-models` with no task, run the selector and show its output.
Do NOT switch the session model — this skill never changes Claude's own model.

```bash
"$(dirname "$0")/../../bin/model-selector"
```

(If unsure of the path, run `model-selector` from PATH after install.) Then tell
the user they can delegate with: `delegasikan ke <model>: <task>`.

## Mode B — Delegate a task

Trigger phrases (Indonesian/English): "delegasikan ke qwen: ...",
"pakai gemini untuk ...", "offload to kimi: ...", "tanya qwen ...".

Steps:
1. Identify the **model** name and the **task**. Valid names are the keys in
   `config.json` (qwen, qwen-plus, qwen-max, gemini, gemini-pro, kimi, gpt4,
   openrouter).
2. If the task needs file contents, read the file yourself and include the
   relevant text in the task string (the sub-model has no file access).
3. Run the router and capture stdout:

   ```bash
   bash skills/sub-models/router.sh <model> "<task>"
   ```

   For long input, pipe via stdin:

   ```bash
   cat somefile.md | bash skills/sub-models/router.sh <model>
   ```
4. Use the captured output to continue the work. Briefly tell the user which
   model you delegated to and summarize/insert the result.

## On error

- Unknown model → router exits 2 and lists valid names; pick the closest or ask.
- Missing API key / wrapper not found → router/wrapper prints a readable error.
  Tell the user how to set the key (see `.env.example`) and, if needed, just do
  the task yourself instead of blocking.

## Rules

- Never switch Claude's own session model. This skill only delegates subtasks.
- Only delegate work where a cheaper model's quality is acceptable. Keep
  reasoning-heavy or correctness-critical work in Claude.
- Always report which sub-model was used so the user can audit token savings.
