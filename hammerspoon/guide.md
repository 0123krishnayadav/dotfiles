# Hammerspoon

`~/.hammerspoon` is linked to this folder. `init.lua` loads each part.

| Part | File | Does |
|---|---|---|
| Dock ring | `ring_dock.lua` | `Option+Space` or a three-finger tap or click shows the Dock in a ring (how to use: top of the file) |
| App hotkeys | `app_keys.lua` | Caps Lock (or Right ⌘) + a letter opens an app; again hides it. Caps Lock or Right ⌘ tapped alone = ⌘` (next window) |
| Screenshot to clipboard | `screenshot_clip.lua` | Copies each new screenshot in `~/Documents/Screenshot` to the clipboard |

**Add an app hotkey on every Mac:** add a line to `APPS` in `app_keys.lua`, with the app's name as in `/Applications` without `.app` (`M = "Mail"`).

**This Mac only (not committed):** `~/.config/hammerspoon/local.lua` (made by `./setup.sh`) adds, changes or turns off letters:

```lua
return {
  apps = {
    M = "Mail",     -- add
    B = "Safari",   -- change
    V = false,      -- turn off
  },
}
```

**Right ⌘ too:** add the letter to `RIGHT_CMD` in `app_keys.lua`. Letters not in it stay plain ⌘ (Right ⌘ + C = Copy).

Caps Lock is turned into Right Control (`hidutil`) while Hammerspoon runs, and back to Caps Lock when it quits. Caps Lock + a key with no app sends Hyper (⌘⌥⌃⇧) + that key. In password fields macOS hides keys from Hammerspoon, so there Caps Lock is plain Control.

**Apply:** menu bar icon → Reload Config. If the Dock ring's trackpad gesture stops working, quit and reopen Hammerspoon instead.

**Check:** `./setup.sh --check`; menu bar icon → Console shows errors.
