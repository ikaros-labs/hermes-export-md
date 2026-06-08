---
name: hermes-export-md
description: Export Hermes Agent sessions (conversations) to Markdown files. Wraps `hermes sessions export` (JSONL) and converts to clean human-readable .md. Use when user asks to save, share, archive, or read past conversations outside Hermes.
version: 1.0.0
author: ikaros-labs
license: MIT
homepage: https://github.com/ikaros-labs/hermes-export-md
when_to_use:
  - user asks to export / save / dump / archive a Hermes conversation
  - user wants a Hermes session in Obsidian, a doc, or shareable form
  - bulk export of all sessions (e.g. for backup or LLM-fine-tuning corpus prep)
---

# hermes-export-md

A small CLI wrapper that turns Hermes session history into Markdown.
Lives at `~/.local/bin/hermes-export-md` (on PATH).

## How it works

1. Shells out to `hermes sessions export [--session-id ID] [--source SRC] FILE.jsonl`
2. Parses each JSONL line (one session per line, with `messages[]` array)
3. Emits Markdown with a metadata block + per-message sections by role

## Usage

```bash
# Find a session ID
hermes sessions list

# Single session → stdout
hermes-export-md 20260608_090803_1a419783

# Single session → file
hermes-export-md 20260608_090803_1a419783 -o ~/hermes-exports/csv-chat.md

# All sessions → directory (one .md per session, named <id>__<title>.md)
hermes-export-md --all                       # default outdir: ~/hermes-exports/
hermes-export-md --all -o /path/to/dir

# Filter by source platform
hermes-export-md --all --source telegram
hermes-export-md --all --source cli

# Include tool calls + results + reasoning (default: hidden for readability)
hermes-export-md <id> --include-tools

# Include the system prompt block (default: hidden — it's huge)
hermes-export-md <id> --include-system
```

## Output format

```markdown
# <Session title>

- **Session ID:** ...
- **Source:** telegram
- **Model:** claude-opus-4-7
- **Started:** 2026-06-08 09:08:03
- **Messages:** 79
- **Estimated cost (USD):** 4.50

## Conversation

### 🧑 User  _(2026-06-08 09:08:07)_

<user message>

### 🤖 Assistant  _(2026-06-08 09:08:07)_

<assistant reply>
```

With `--include-tools`, tool calls and tool results render as `<details>`-wrapped blocks so the conversation stays readable.

## Defaults & filtering rules

- `session_meta` messages are always skipped
- Tool messages and assistant-with-only-tool-calls turns are skipped unless `--include-tools`
- System prompt is skipped unless `--include-system` (it's typically 10k+ chars of Hermes boilerplate)

## Session JSONL schema (for reference / extending)

Top-level keys: `id, source, user_id, model, system_prompt, started_at, ended_at, message_count, tool_call_count, estimated_cost_usd, title, messages`

Per-message keys: `id, role, content, tool_call_id, tool_calls, tool_name, timestamp, reasoning, reasoning_content`

`content` may be a string OR a list of blocks (`{type: text|image|tool_use|tool_result, ...}`) — the script handles both.

## Pitfalls

- `hermes sessions export` writes a single newline-delimited JSON per session (one session = one giant line). Don't try to stream it as standard JSONL of *messages*.
- `~/.local/bin` must be on PATH. Confirm with `echo $PATH | tr ':' '\n' | grep .local/bin`.
- For very long sessions, prefer `--output` over stdout to avoid Telegram message limits if running from chat.
- The script is plain Python stdlib (no deps) — runs with system `python3`.
- When `-o` points to a path whose parent directory doesn't exist (e.g. `~/hermes-exports/foo.md` on a fresh machine), Python's `Path.write_text` raises `FileNotFoundError`. The script already calls `outp.parent.mkdir(parents=True, exist_ok=True)` for the single-file branch — preserve that if you refactor.
- Common Obsidian inbox usage: `hermes-export-md <id> -o ~/obsidian-vault/inbox/YYYY-MM-DD-<slug>.md`. The vault is a plain local directory (Obsidian headless sync handles replication), so no special FUSE/WebDAV handling needed.

## Maintenance

Source: `~/.local/bin/hermes-export-md` (single-file Python script, ~200 LOC).
To modify: open with `read_file` + `patch`. Re-test with the sample session ID above.

## Distribution & updates (sharing publicly)

If publishing this tool to GitHub for other Hermes users, the install + update story uses Hermes's native URL-skill support — no custom registry needed.

**Install (two commands, copy-pasteable):**

```bash
# 1. CLI script
curl -fsSL https://raw.githubusercontent.com/<owner>/hermes-export-md/main/hermes-export-md \
  -o ~/.local/bin/hermes-export-md && chmod +x ~/.local/bin/hermes-export-md

# 2. Hermes skill (autoloads when relevant)
hermes skills install https://raw.githubusercontent.com/<owner>/hermes-export-md/main/SKILL.md
```

`hermes skills install` accepts a direct `https://…/SKILL.md` URL (not just hub IDs) — confirmed in the `hermes-agent` skill's CLI reference.

**Skill updates (built-in):**

Add `version:` to SKILL.md frontmatter so Hermes can compare and update:

```yaml
---
name: hermes-export-md
description: ...
version: 1.0.0
---
```

Users then run `hermes skills check` to see what's outdated and `hermes skills update` to pull new versions. The author bumps `version:` (semver), pushes to the repo, and `hermes skills update` picks it up on the next run. **Verify this URL-install update flow before promising it in a README** — hub-installed skills definitely update this way; URL-installed behavior should be confirmed empirically per Hermes release.

**Script updates (no built-in mechanism):**

Three options ordered by user-effort:

1. **Manual re-curl** — document the same install one-liner as the update one-liner. Idempotent, zero new code.
2. **`--update` self-update flag** — small `urllib.request` block in the script: fetch the raw URL, write to `__file__`, exit. ~20 LOC.
3. **`install.sh` that handles both script + skill** — single URL users can re-curl for both install and update. Most polished. Recommended for any repo that publishes more than one artifact.

**Recommended repo layout for publishing:**

```
hermes-export-md/
├── README.md          ← install one-liner, usage, screenshot
├── hermes-export-md   ← the script (with shebang, executable bit)
├── SKILL.md           ← versioned skill
├── install.sh         ← optional: bundles script + skill install
└── LICENSE
```

Keep `SKILL.md` and the script at the repo root so raw URLs stay short and stable.
