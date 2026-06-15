# claude-statusline-skill

A reusable [Claude Code](https://claude.com/claude-code) skill that installs a
**Powerlevel10k-inspired status line**.

It shows (left to right, separated by ` · `):

1. **Current directory** (cyan, `~`-abbreviated)
2. **Git repo** (blue) — `owner/name`, plus worktree name when applicable
3. **Model name** (dimmed)
4. **Context used %** — color-coded green/yellow/red
5. **5h and 7d rate limits** — color-coded, with reset time when available

## Install on a new machine

Clone this repo into your Claude Code skills directory:

```bash
git clone https://github.com/miguelobando/claude-statusline-skill.git \
  ~/.claude/skills/p10k-statusline
```

Then, in Claude Code, ask:

> install the p10k-statusline statusline

Claude will copy `statusline.sh` to `~/.claude/statusline.sh` and wire it into
`~/.claude/settings.json`.

### Manual install (without Claude)

```bash
cp ~/.claude/skills/p10k-statusline/statusline.sh ~/.claude/statusline.sh
chmod +x ~/.claude/statusline.sh
```

Add to `~/.claude/settings.json`:

```json
{
  "statusLine": { "type": "command", "command": "~/.claude/statusline.sh" }
}
```

## Requirements

- `jq` (the script uses `/usr/bin/jq` on macOS — edit the `jq_bin` variable if
  yours is elsewhere).
- Reset times use macOS `date -r`. On Linux, change `date -r "$1"` to
  `date -d "@$1"` inside the `fmt_reset` function.
