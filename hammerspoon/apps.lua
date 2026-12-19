-- App hotkeys on every Mac: Caps Lock or Right ⌘ + a letter opens the app (app_keys.lua does it).
-- Name as in /Applications without .app. This Mac only: ~/.config/hammerspoon/local.lua, same
-- shape; there false turns a letter off. After editing either: menu bar icon → Reload Config.
return {
  apps = {
    B = "Brave Browser",
    C = "Claude", -- Claude Code (Right ⌘ + C is no longer Copy: use left ⌘)
    G = "Brave Browser",
    F = "Finder", -- new windows open your home folder (macos/setup.sh)
    T = "Ghostty",
    V = "Visual Studio Code",
  },
}
