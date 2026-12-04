# Raycast

[← Optional](../README.md)

`setup.sh` installs Raycast (Brewfile). Its settings live in Raycast's own encrypted database, not in this repo, so they're set by hand. App hotkeys (Hyper B/F/T/V) are in Hammerspoon now: `hammerspoon/app_keys.lua`.

**Leaving a Mac?** Export first: Raycast → Settings → Advanced → Export, and keep the file out of git.

1. **Free `⌘ Space`:** `./setup.sh macos_settings` turns off Spotlight's shortcut. By hand: System Settings → Keyboard → Keyboard Shortcuts → Spotlight → turn off "Show Spotlight search".
2. **Raycast hotkey:** open Raycast and set its hotkey to `⌘ Space` (Settings → General → Raycast Hotkey).
3. **Accessibility:** `./setup.sh permissions` opens the pane; turn Raycast on in System Settings → Privacy & Security → Accessibility.
4. **Coming from another Mac?** Settings → Advanced → Import, and pick the export. It brings back step 5; check it anyway. Step 6 is a local extension, so install it either way.
5. **`term` alias:** Settings → Extensions → Applications → Ghostty → Alias → type `term`. Typing `term` in Raycast now shows Ghostty first.
6. **File Actions** (own extension, needs [Node](../node/README.md)):

   ```bash
   git clone git@github.com:0123krishnayadav/raycast-file-action.git ~/Desktop/raycast-extension/file-actions
   cd ~/Desktop/raycast-extension/file-actions && npm install && npm run dev
   ```

   (or Raycast → Import Extension). Then in Settings → Extensions → File Actions, set its hotkey to `Opt Cmd O` (acts on the Finder selection) and its Terminal App to Ghostty.
7. **Leave Hammerspoon's keys alone:** `Option+Space` (Dock ring) and Hyper + an app letter. A Raycast hotkey on one of them wins and Hammerspoon's doesn't fire; clear it in Settings → Extensions.

**Check:** `⌘ Space` opens Raycast, typing `term` lists Ghostty first, and `Opt Cmd O` on a file in Finder opens File Actions.

**Uninstall:** `./setup.sh --uninstall` doesn't cover Raycast (no tool folder): `brew uninstall --cask raycast`, and `rm -rf ~/Desktop/raycast-extension/file-actions` for File Actions.
