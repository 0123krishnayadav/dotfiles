-- Hammerspoon, linked to ~/.hammerspoon by setup.sh. After editing: menu bar icon → Reload Config.
require("hs.ipc") -- lets the `hs` command talk to the running app (setup.sh --check uses it)
hs.autoLaunch(true) -- open at login

ringDock = require("ring_dock") -- global, so it isn't garbage-collected
ringDock.start()

screenshotClip = require("screenshot_clip") -- global, so it isn't garbage-collected
screenshotClip.start()

appKeys = require("app_keys") -- global, so it isn't garbage-collected
appKeys.start()
require("side_width") -- sideWidth("left", 40), for Raycast's l/r script commands
require("even_windows").start() -- Caps Lock + =: fit other windows beside the focused one (beta)
