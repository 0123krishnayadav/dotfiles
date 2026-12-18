# zsh

`~/.config/zsh` is linked to this folder, and `~/.zshenv` to `.zshenv` (it points zsh here).

| To change | Edit |
|---|---|
| Environment variables for every shell and script | `.zshenv` (variables only, no output) |
| PATH, `EDITOR` | `.zprofile` |
| Oh My Zsh plugins, history, shell options | `.zshrc` (only below "User settings" for options) |
| Aliases | `aliases.zsh` |
| Key bindings | `keybindings.zsh` |
| Shell functions | `functions.zsh` |
| Prompt | `prompt.omp.json` (Oh My Posh), `prompt.zsh` (fallback without it) |

**This Mac only (not committed):** `~/.zshrc.local` for this Mac's or secret settings, `~/.zshrc` / `~/.zprofile` for lines an app asks you to add. Both are loaded automatically.

Installers write to `~/.zshrc` on their own: `ZDOTDIR` isn't exported to programs (end of `.zshrc`), so they don't touch this folder.

**Apply:** `src` (reloads the shell), or open a new tab. PATH changes need a new tab.

**Check:** `./setup.sh --check` (every file parses, and a new shell prints no errors).
