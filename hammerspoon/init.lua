-- Hammerspoon, linked to ~/.hammerspoon by setup.sh. After editing: menu bar icon → Reload Config.
require("hs.ipc") -- lets the `hs` command talk to the running app (setup.sh --check uses it)
hs.autoLaunch(true) -- open at login

ringDock = require("ring_dock") -- global, so it isn't garbage-collected
ringDock.start()

require("screenshot_clip").start() -- copies each new screenshot to the clipboard
require("app_keys").start() -- Caps Lock / Right ⌘ + a letter opens an app (apps.lua, local.lua)
require("side_width") -- sideWidth("left", 40), for Raycast's l/r script commands
require("links").start() -- default browser: all links in local.lua's browser (off if unset)
require("even_windows").start() -- Caps Lock + =: fit other windows beside the focused one (beta)
