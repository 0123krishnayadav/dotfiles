# Raycast

[← Optional](../README.md)

`setup.sh` installs Raycast (Brewfile). Its settings live in Raycast's own encrypted database, not in this repo, so they're set by hand. App hotkeys (Caps Lock + B/F/T/V) are in Hammerspoon now: `hammerspoon/apps.lua`.

**Leaving a Mac?** Export first: Raycast → Settings → Advanced → Export, and keep the file out of git.

## What's customised

Everything else is Raycast's default. An import (step 4) brings all of this back.

| Where in Settings | Setting |
|---|---|
| General → Raycast Hotkey | `⌘ Space` |
| Advanced | Hotkey preset "Improved", navigation Emacs (`Ctrl N` down, `Ctrl P` up in results, as well as the arrows), page navigation `[` `]` |
| Extensions → Applications → Ghostty | Alias `ter` |
| Extensions → Window Management | Aliases below; window gaps inner 8, outer 0 |
| Extensions → Clipboard History | Hotkey `⌘ H`, kept 3 months, ignores Keychain Access and Passwords |
| Extensions → File Actions | Hotkey `⌘ O` (step 6), Terminal App Ghostty |
| Extensions → Script Commands | Folder `~/dotfiles/optional/raycast/scripts`, aliases `l` and `r` (step 7); **Keep Running** (step 7) |

Window aliases, full height at a set width (type the alias in Raycast, then Enter):

| Width | Left | Right | Command (left / right) |
|---|---|---|---|
| 25% | `l25` | `r25` | First Fourth / Last Fourth |
| 33% | `l33` | `r33` | First Third / Last Third |
| 50% | `l50` | `r50` | Left Half / Right Half |
| 66% | `l66` | `r66` | First Two Thirds / Last Two Thirds |
| 75% | `l75` | `r75` | First Three Fourths / Last Three Fourths |

Any other width: `l` or `r`, **space**, the number, Enter (`r 37` = right 37%), from 10 to 100. These are this repo's script commands ([scripts/](scripts/)); Hammerspoon does the resize (`hammerspoon/side_width.lua`), with the same 8 px gap.

To set one by hand: Settings → Extensions → Window Management → the command → Alias. An export can also hold leftovers from removed apps (a Herdr `ter` alias, a "Terminal 2" hotkey); they do nothing.

## Steps

1. **Free `⌘ Space`:** `./setup.sh macos_settings` turns off Spotlight's shortcut. By hand: System Settings → Keyboard → Keyboard Shortcuts → Spotlight → turn off "Show Spotlight search".
2. **Raycast hotkey:** open Raycast and set its hotkey to `⌘ Space` (Settings → General → Raycast Hotkey).
3. **Accessibility:** `./setup.sh permissions` opens the pane; turn Raycast on in System Settings → Privacy & Security → Accessibility.
4. **Coming from another Mac?** Settings → Advanced → Import, and pick the export. It brings back step 5 and the window aliases; check them anyway. Step 6 is a local extension, so install it either way.
5. **`ter` alias:** Settings → Extensions → Applications → Ghostty → Alias → type `ter`. Typing `ter` in Raycast now shows Ghostty first.
6. **File Actions** (own extension, needs [Node](../node/README.md)):

   ```bash
   git clone git@github.com:0123krishnayadav/raycast-file-action.git ~/Desktop/raycast-extension/file-actions
   cd ~/Desktop/raycast-extension/file-actions && npm install && npm run dev
   ```

   (or Raycast → Import Extension). Then in Settings → Extensions → File Actions, set its hotkey to `⌘ O` (acts on the Finder selection) and its Terminal App to Ghostty.
7. **Any-width `l`/`r`** (needs Hammerspoon running): Settings → Extensions → Script Commands → Add Directories → `~/dotfiles/optional/raycast/scripts`. Then give **Left Width** the alias `l` and **Right Width** the alias `r` (Settings → Extensions → Script Commands → the command → Alias). The same folder adds **Keep Running**: run it once to keep the Mac awake with the lid closed and the screen off (asks for your password), again to stop (`macos/keep-running.sh toggle`).
8. **Leave Hammerspoon's keys alone:** `Option+Space` (Dock ring). A Raycast hotkey on it wins and Hammerspoon's doesn't fire; clear it in Settings → Extensions.

**Check:** `⌘ Space` opens Raycast, typing `ter` lists Ghostty first, `l50` puts the window on the left half, `r 37` puts it on the right at 37%, and `⌘ O` on a file in Finder opens File Actions.

**Uninstall:** `./setup.sh --uninstall` doesn't cover Raycast (no tool folder): `brew uninstall --cask raycast`, and `rm -rf ~/Desktop/raycast-extension/file-actions` for File Actions.
