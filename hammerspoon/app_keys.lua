-- App hotkeys: Caps Lock + a letter opens an app or brings it to the front; pressed again while
-- it's in front, it hides the app and goes back to the one before. Right ⌘ does the same, only
-- with the letters in RIGHT_CMD. Tapping either key alone sends ⌘` (next window).
-- Caps Lock + any other key sends Hyper (⌘⌥⌃⇧) + that key.
-- Caps Lock is turned into Right Control (Macs have none) while Hammerspoon runs, and back when
-- it quits. A modifier, not a plain key: every key event says whether it's held, so a missed
-- key-up (password fields hide keys from Hammerspoon) can't leave it stuck down.
-- Per Mac: ~/.config/hammerspoon/local.lua (not in the repo; ./setup.sh makes it)
-- can add, change or turn off a letter. After editing: menu bar icon → Reload Config.

local M = {}

local APPS = {
  B = "Brave Browser", -- G too, unless local.lua sets G
  F = "Finder", -- new windows open your home folder (macos/setup.sh)
  T = "Ghostty",
  V = "Visual Studio Code",
}

-- Right ⌘ + these letters opens apps; any other letter stays plain ⌘ (Right ⌘ + C = Copy).
-- S is for an app set in local.lua on one Mac.
local RIGHT_CMD = { B = true, F = true, G = true, S = true, T = true, V = true }

local TAP = 1 -- seconds: a key held longer than this and let go isn't a tap

local LOCAL = os.getenv("HOME") .. "/.config/hammerspoon/local.lua"

local types = hs.eventtap.event.types
local CAPS, RCMD = hs.keycodes.map.rightctrl, hs.keycodes.map.rightcmd
local CAPS_DOWN = hs.eventtap.event.rawFlagMasks.deviceRightControl
local RCMD_DOWN = hs.eventtap.event.rawFlagMasks.deviceRightCommand
local AUTOREPEAT = hs.eventtap.event.properties.keyboardEventAutorepeat
local HYPER = { cmd = true, alt = true, ctrl = true, shift = true }

-- HID usage codes: 0x39 Caps Lock, 0xE4 Right Control
local CAPS_TO_RCTRL = '{"UserKeyMapping":[{"HIDKeyboardModifierMappingSrc":0x700000039,"HIDKeyboardModifierMappingDst":0x7000000E4}]}'
local NO_MAPPING = '{"UserKeyMapping":[]}'

local function hidutil(mapping)
  hs.execute("/usr/bin/hidutil property --set '" .. mapping .. "' >/dev/null")
end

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

local function toggle(app)
  -- Already in front: hide it, which goes back to the app before. Matched on the .app file
  -- name, since some apps' names differ from it (Visual Studio Code is "Code")
  local front = hs.application.frontmostApplication()
  local path = front and front:path() or ""
  if path:match("[^/]+$") == app .. ".app" then
    front:hide()
  else
    hs.application.launchOrFocus(app)
  end
end

local function nextWindow() hs.eventtap.keyStroke({ "cmd" }, "`", 0) end

-- Run outside the event tap, so a slow app launch can't hold up typing
local function later(fn, ...)
  local args = { ... }
  hs.timer.doAfter(0, function() fn(table.unpack(args)) end)
end

function M.start()
  local apps = {}
  for k, v in pairs(APPS) do apps[k] = v end
  for k, v in pairs(localApps()) do
    if type(k) == "string" then apps[k:upper()] = v end
  end
  if apps.G == nil then apps.G = apps.B end

  -- For telling a tap: nil, or the key held down: { at = when, used = another key or click came with it }
  local caps, rcmd
  local function tapped(k) return not k.used and hs.timer.secondsSinceEpoch() - k.at < TAP end
  local function used()
    if caps then caps.used = true end
    if rcmd then rcmd.used = true end
  end

  M.tap = hs.eventtap.new({ types.keyDown, types.keyUp, types.flagsChanged,
    types.leftMouseDown, types.rightMouseDown, types.otherMouseDown }, function(e)
    local t, code = e:getType(), e:getKeyCode()
    local raw = e:rawFlags()
    if t == types.flagsChanged then
      if code == CAPS then
        if raw & CAPS_DOWN ~= 0 then
          caps = { at = hs.timer.secondsSinceEpoch() }
        else
          if caps and tapped(caps) then later(nextWindow) end
          caps = nil
        end
      elseif code == RCMD then
        if raw & RCMD_DOWN ~= 0 then
          rcmd = { at = hs.timer.secondsSinceEpoch() }
        else
          if rcmd and tapped(rcmd) then later(nextWindow) end
          rcmd = nil
        end
      else
        used()
      end
      return false
    end
    if t ~= types.keyDown and t ~= types.keyUp then -- a click
      used()
      return false
    end

    local down = t == types.keyDown
    if down then used() end
    local name = hs.keycodes.map[code]
    local app = name and apps[name:upper()]
    local first = down and e:getProperty(AUTOREPEAT) == 0
    if raw & CAPS_DOWN ~= 0 then
      if app then
        if first then later(toggle, app) end
        return true
      end
      e:setFlags(HYPER)
      return false
    end
    if raw & RCMD_DOWN ~= 0 and app and RIGHT_CMD[name:upper()] then
      local f = e:getFlags()
      if f.cmd and not (f.alt or f.ctrl or f.shift) then
        if first then later(toggle, app) end
        return true
      end
    end
    return false
  end):start()

  hidutil(CAPS_TO_RCTRL)
  hs.shutdownCallback = function() hidutil(NO_MAPPING) end -- Caps Lock works again after a quit
  -- Waking from sleep can drop the mapping; macOS switches the tap off if it ever stalls
  M.wake = hs.caffeinate.watcher.new(function(ev)
    if ev == hs.caffeinate.watcher.systemDidWake then hidutil(CAPS_TO_RCTRL) end
  end):start()
  M.watchdog = hs.timer.doEvery(5, function()
    if not M.tap:isEnabled() then M.tap:start() end
  end)
end

return M
