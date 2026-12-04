# Hammerspoon

`~/.hammerspoon` is linked to this folder. `init.lua` loads each part.

| Part | File | Does |
|---|---|---|
| Dock ring | `ring_dock.lua` | `Option+Space` or a three-finger tap or click shows the Dock in a ring (how to use: top of the file) |
| App hotkeys | `app_keys.lua` | Hyper + a letter opens an app; again hides it |
| Screenshot to clipboard | `screenshot_clip.lua` | Copies each new screenshot in `~/Documents/Screenshot` to the clipboard |

**Add an app hotkey on every Mac:** add a line to `APPS` in `app_keys.lua`, with the app's name as in `/Applications` without `.app` (`M = "Mail"`).

**This Mac only (not committed):** `~/.config/hammerspoon/local.lua` (made by `./setup.sh hammerspoon`) adds, changes or turns off letters:

```lua
return {
  apps = {
    M = "Mail",     -- add
    B = "Safari",   -- change
    V = false,      -- turn off
  },
}
```

Caps Lock + any letter is Hyper; Right ⌘ only with the letters in [karabiner/](../karabiner/guide.md). A Raycast hotkey on the same keys wins over Hammerspoon's.

**Apply:** menu bar icon → Reload Config. If the Dock ring's trackpad gesture stops working, quit and reopen Hammerspoon instead.

**Check:** `./setup.sh --check`; menu bar icon → Console shows errors.
