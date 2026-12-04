-- App hotkeys: Hyper + a letter opens an app or brings it to the front; pressed again while
-- it's in front, it hides the app and goes back to the one before.
-- Hyper = Caps Lock, or Right ⌘ with the letters listed in karabiner/karabiner.json.
-- Per Mac: ~/.config/hammerspoon/local.lua (not in the repo; ./setup.sh hammerspoon makes it)
-- can add, change or turn off a letter. After editing: menu bar icon → Reload Config.

local M = {}

local HYPER = { "cmd", "alt", "ctrl", "shift" }

local APPS = {
  B = "Brave Browser", -- Hyper G too: Karabiner turns it into Hyper B
  F = "Finder", -- new windows open your home folder (macos/setup.sh)
  T = "Ghostty",
  V = "Visual Studio Code",
}

local LOCAL = os.getenv("HOME") .. "/.config/hammerspoon/local.lua"

-- The local file returns { apps = { X = "App name", B = false } }; false turns a letter off
local function localApps()
  if not hs.fs.attributes(LOCAL) then return {} end
  local ok, cfg = pcall(dofile, LOCAL)
  if not ok or type(cfg) ~= "table" or (cfg.apps ~= nil and type(cfg.apps) ~= "table") then
    hs.alert.show("~/.config/hammerspoon/local.lua has an error: menu bar icon → Console")
    print(cfg)
    return {}
  end
  return cfg.apps or {}
end

function M.start()
  local apps = {}
  for k, v in pairs(APPS) do apps[k] = v end
  for k, v in pairs(localApps()) do
    if type(k) == "string" then apps[k:upper()] = v end
  end
  M.hotkeys = {}
  for key, app in pairs(apps) do
    if app then
      table.insert(M.hotkeys, hs.hotkey.bind(HYPER, key, function()
        -- Already in front: hide it, which goes back to the app before. Matched on the .app file
        -- name, since some apps' names differ from it (Visual Studio Code is "Code")
        local front = hs.application.frontmostApplication()
        local path = front and front:path() or ""
        if path:match("[^/]+$") == app .. ".app" then
          front:hide()
        else
          hs.application.launchOrFocus(app)
        end
      end))
    end
  end
end

return M
