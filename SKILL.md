---
name: p10k-statusline
description: Install a Powerlevel10k-inspired Claude Code statusline (dir · git repo · model · context % · 5h/7d rate limits). Use when the user wants to set up, install, or restore this custom statusline on a machine.
---

# p10k-statusline

Installs a custom Claude Code status line, inspired by Powerlevel10k, that shows
(left to right, separated by ` · `):

1. **Current directory** (cyan, `~`-abbreviated)
2. **Git repo** (blue) — `owner/name`, plus worktree name when applicable
3. **Model name** (dimmed)
4. **Context used %** — color-coded green/yellow/red
5. **5h and 7d rate limits** — color-coded, with reset time when available

## Installation steps

When the user asks to install/set up this statusline, do the following:

1. Copy the bundled `statusline.sh` (in this skill's directory) to
   `~/.claude/statusline.sh` and make it executable:
   ```bash
   cp "<skill-dir>/statusline.sh" ~/.claude/statusline.sh
   chmod +x ~/.claude/statusline.sh
   ```

2. Point `~/.claude/settings.json` at the script. Merge this into the existing
   JSON (create the file as `{}` first if it does not exist) without clobbering
   other settings:
   ```json
   {
     "statusLine": {
       "type": "command",
       "command": "~/.claude/statusline.sh"
     }
   }
   ```
   Use `jq` to merge safely, e.g.:
   ```bash
   tmp=$(mktemp)
   jq '.statusLine = {"type":"command","command":"~/.claude/statusline.sh"}' \
     ~/.claude/settings.json > "$tmp" && mv "$tmp" ~/.claude/settings.json
   ```

3. Confirm `jq` is installed (the script depends on it). On macOS the script
   uses `/usr/bin/jq`; if `jq` lives elsewhere, update the `jq_bin` variable at
   the top of `~/.claude/statusline.sh`.

4. Tell the user the statusline will appear on the next prompt render (or after
   restarting Claude Code).

## Notes

- The script reads the session JSON Claude Code pipes to it on stdin
  (`.model`, `.workspace`, `.context_window`, `.rate_limits`).
- Reset times use macOS `date -r`. On Linux, change `date -r "$1"` to
  `date -d "@$1"` inside `fmt_reset`.
