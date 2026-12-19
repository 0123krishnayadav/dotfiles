# Claude Code

`setup.sh` links the status line and sound scripts into `~/.claude/` and adds the repo's keys to `~/.claude/settings.json` (Claude Code owns that file, so it isn't linked).

| To change | Edit |
|---|---|
| Status line | `statusline-command.sh` (applies right away) |
| Sounds (when a turn ends, when it asks) | `hooks.json` (which sound), `sound.sh` (how it plays) |
| Mods (`helper-desk`, `cache-clock`) | `mods/<name>/` |
| When it auto-compacts (256k) | `claude_settings` in `setup.sh`, or `/autocompact 150k` in a session |

**Add a mod:** a new folder in `mods/`, then `./setup.sh --link` once so `settings.json` lists it.

**Apply:** mods reload when the turn ends. A change to `hooks.json` needs `./setup.sh --link`.

**Check:** `./setup.sh --check` (status line renders, each mod passes `claude plugin validate` and its tests).
