# hermes-export-md

Export [Hermes Agent](https://github.com/NousResearch/hermes-agent) conversations to clean Markdown.

Wraps `hermes sessions export` (JSONL) and converts each session into a readable `.md` — one file per session, role-tagged, with timestamps. Tool calls and the system prompt are hidden by default so it reads like a transcript, not a debug log.

Perfect for piping past chats into Obsidian, sharing snippets, archiving, or feeding back into another LLM.

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/ikaros-labs/hermes-export-md/main/install.sh | bash
```

This installs the CLI to `~/.local/bin/hermes-export-md` and registers the Hermes skill so the agent picks the tool up automatically.

**Update** by re-running the same command. It's idempotent.

### Manual install

If you don't want to pipe `curl` into `bash`:

```bash
# CLI
curl -fsSL https://raw.githubusercontent.com/ikaros-labs/hermes-export-md/main/hermes-export-md \
  -o ~/.local/bin/hermes-export-md && chmod +x ~/.local/bin/hermes-export-md

# Hermes skill (optional but recommended)
hermes skills install https://raw.githubusercontent.com/ikaros-labs/hermes-export-md/main/SKILL.md
```

### Requirements

- `python3` (stdlib only — no pip deps)
- `hermes` on `$PATH` (the [Hermes Agent CLI](https://github.com/NousResearch/hermes-agent))
- `~/.local/bin` on your `$PATH`

## Usage

```bash
hermes sessions list                              # find session IDs

hermes-export-md <id>                             # → stdout
hermes-export-md <id> -o ~/notes/chat.md          # single → file
hermes-export-md --all                            # → ~/hermes-exports/<id>__<title>.md
hermes-export-md --all -o /path/to/dir            # → custom directory

hermes-export-md --all --source telegram          # filter by source platform
hermes-export-md --all --source cli

hermes-export-md <id> --include-tools             # show tool calls + results
hermes-export-md <id> --include-system            # include the system prompt
```

## Output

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

With `--include-tools`, tool calls and results render as collapsible `<details>` blocks so the transcript stays readable.

## Updating

Re-run the installer:

```bash
curl -fsSL https://raw.githubusercontent.com/ikaros-labs/hermes-export-md/main/install.sh | bash
```

For the skill specifically, `hermes skills update` also works once it's installed.

## Uninstall

```bash
rm ~/.local/bin/hermes-export-md
hermes skills uninstall hermes-export-md   # if the skill was installed
```

## License

MIT — see [LICENSE](LICENSE).
