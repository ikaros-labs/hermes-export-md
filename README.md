# hermes-export-md

Export [Hermes Agent](https://github.com/NousResearch/hermes-agent) conversations to clean Markdown.

Wraps `hermes sessions export` (JSONL) and converts each session into a readable `.md` — one file per session, role-tagged, with timestamps. Tool calls and the system prompt are hidden by default so it reads like a transcript, not a debug log.

Perfect for piping past chats into Obsidian, sharing snippets, archiving, or feeding back into another LLM.

## Install

Two short commands — copy, paste, done.

```bash
# 1. CLI
curl -fsSL https://raw.githubusercontent.com/ikaros-labs/hermes-export-md/main/hermes-export-md \
  -o ~/.local/bin/hermes-export-md && chmod +x ~/.local/bin/hermes-export-md

# 2. Hermes skill (optional — lets the agent reach for it automatically)
hermes skills install https://raw.githubusercontent.com/ikaros-labs/hermes-export-md/main/SKILL.md
```

Requires `python3` (stdlib only — no pip deps), `hermes` on `$PATH`, and `~/.local/bin` on your `$PATH`.

## Update

Re-run the two install commands above. The skill also responds to `hermes skills update`.

## Usage

Once the skill is installed, Hermes picks the tool up automatically. Just ask:

> "export this conversation to markdown"

> "save our last chat about the deploy script into my Obsidian inbox"

> "dump all my telegram sessions from the last week into ~/archive/"

> "export session `20260608_090803_1a419783` and share it with me"

> "give me a clean markdown transcript of this chat, no tool calls"

The agent figures out which flags to use (`-o`, `--all`, `--source`, `--include-tools`, etc.) from your prompt.

## CLI usage

For direct use:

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

## Uninstall

```bash
rm ~/.local/bin/hermes-export-md
hermes skills uninstall hermes-export-md   # if the skill was installed
```

## License

MIT — see [LICENSE](LICENSE).
