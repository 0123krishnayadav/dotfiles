# Hammerspoon

`~/.hammerspoon` is linked to this folder. `init.lua` loads each part.

| Part | File | Does |
|---|---|---|
| Dock ring | `ring_dock.lua` | `Option+Space` or a three-finger tap or click shows the Dock in a ring (how to use: top of the file) |
| App hotkeys | `app_keys.lua`, letters in `apps.lua` | Caps Lock (or Right ⌘) + a letter opens an app (a new window if it has none showing); again hides it. Caps Lock or Right ⌘ tapped alone = ⌘` (next window). Right ⌘ + Option pressed together and let go locks the screen |
| Window width for Raycast | `side_width.lua` | `sideWidth("left", 40)`: the focused window full height at 40% width; Raycast's `l 40` / `r 40` call it ([guide](../optional/raycast/README.md)) |
| Screenshot to clipboard | `screenshot_clip.lua` | Copies each new screenshot in `~/Documents/Screenshot` to the clipboard |
| Links | `links.lua` | Default browser that opens every link in one browser and profile, set in `local.lua`: `browser = { app = "Google Chrome", profile = "Profile 1" }` (how to stop: top of the file). Off when not set |

**Add an app hotkey on every Mac:** add a line to `apps.lua`, with the app's name as in `/Applications` without `.app` (`M = "Mail"`).

**This Mac only (not committed):** `~/.config/hammerspoon/local.lua` (made by `./setup.sh`), same shape, adds, changes or turns off letters, and sets the browser for links:

```lua
return {
  browser = { app = "Google Chrome", profile = "Profile 1" }, -- every link opens here (profile optional)
  apps = {
    M = "Mail",     -- add
    B = "Safari",   -- change
    V = false,      -- turn off
  },
}
```

**The app's name** is its file name without `.app`: `ls /Applications /System/Applications` (Apple's own apps are in the second, e.g. `S = "System Settings"`). Not the name in the menu bar: VS Code shows "Code", but its file is `Visual Studio Code.app`.

Every letter in either file works with Caps Lock and Right ⌘, so Right ⌘ + that letter is no longer ⌘ + it (left ⌘ is untouched).

Caps Lock is turned into Right Control (`hidutil`) while Hammerspoon runs, and back to Caps Lock when it quits. Caps Lock + a key with no app does nothing; Right ⌘ + it is plain ⌘ (Right ⌘ + X = Cut). In password fields macOS hides keys from Hammerspoon, so there Caps Lock is plain Control.

**Apply:** menu bar icon → Reload Config. If the Dock ring's trackpad gesture stops working, quit and reopen Hammerspoon instead.

**Check:** `./setup.sh --check`; menu bar icon → Console shows errors.
