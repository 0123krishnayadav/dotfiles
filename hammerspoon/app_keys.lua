-- App hotkeys: Caps Lock + a letter opens an app or brings it to the front; pressed again while
-- it's in front, it hides the app and goes back to the one before. Right ⌘ does the same (so
-- Right ⌘ + an app's letter isn't ⌘ + that letter). Tapping either key alone sends ⌘` (next window).
-- Right ⌘ + Option pressed together and let go, with no other key, locks the screen (on the let go,
-- so Right ⌘ + Option + a key is still ⌘⌥ + that key).
-- Caps Lock + any other key does nothing; Right ⌘ + any other key is plain ⌘.
-- Caps Lock is turned into Right Control (Macs have none) while Hammerspoon runs, and back when
-- it quits. A modifier, not a plain key: every key event says whether it's held, so a missed
-- key-up (password fields hide keys from Hammerspoon) can't leave it stuck down.
-- The letters: apps.lua (every Mac), then ~/.config/hammerspoon/local.lua (this Mac, not in the
-- repo; ./setup.sh makes it) adds, changes or turns off some. After editing: Reload Config.

local M = {}

local TAP = 1 -- seconds: a key held longer than this and let go isn't a tap

local CONFIGS = { hs.configdir .. "/apps.lua", os.getenv("HOME") .. "/.config/hammerspoon/local.lua" }

local types = hs.eventtap.event.types
local CAPS, RCMD = hs.keycodes.map.rightctrl, hs.keycodes.map.rightcmd
local ALT, RALT = hs.keycodes.map.alt, hs.keycodes.map.rightalt
local CAPS_DOWN = hs.eventtap.event.rawFlagMasks.deviceRightControl
local RCMD_DOWN = hs.eventtap.event.rawFlagMasks.deviceRightCommand
local AUTOREPEAT = hs.eventtap.event.properties.keyboardEventAutorepeat

-- HID usage codes: 0x39 Caps Lock, 0xE4 Right Control
local CAPS_TO_RCTRL = '{"UserKeyMapping":[{"HIDKeyboardModifierMappingSrc":0x700000039,"HIDKeyboardModifierMappingDst":0x7000000E4}]}'
local NO_MAPPING = '{"UserKeyMapping":[]}'

local function hidutil(mapping)
  hs.execute("/usr/bin/hidutil property --set '" .. mapping .. "' >/dev/null")
end

-- Each file returns { apps = { X = "App name", B = false } }; false turns a letter off
local function configApps(path)
  if not hs.fs.attributes(path) then return {} end
  local ok, cfg = pcall(dofile, path)
  if not ok or type(cfg) ~= "table" or (cfg.apps ~= nil and type(cfg.apps) ~= "table") then
    hs.alert.show(path .. " has an error: menu bar icon → Console")
    print(cfg)
    return {}
  end
  return cfg.apps or {}
end

-- In front with no window on screen (last one closed or minimized, as browsers do) counts as not
-- in front: the first press hid an app you couldn't see and it took a second press to open it
local function showing(a)
  for _, w in ipairs(a:visibleWindows()) do
    if w:isStandard() then return true end
  end
  return false
end

local function toggle(app)
  -- Already in front: hide it and go back to the app behind. Matched on the .app file name,
  -- since some apps' names differ from it (Visual Studio Code is "Code")
  local front = hs.application.frontmostApplication()
  local path = front and front:path() or ""
  -- Windows asked for only here: asking an app over Accessibility can be slow
  if path:match("[^/]+$") == app .. ".app" and showing(front) then
    -- Switch first: hidden on its own, Finder (it owns the desktop) stays the front app, and
    -- the next press hid it again instead of opening it
    for _, w in ipairs(hs.window.orderedWindows()) do
      local a = w:application()
      if a and a:pid() ~= front:pid() then a:activate() break end
    end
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
  for _, path in ipairs(CONFIGS) do
    for k, v in pairs(configApps(path)) do
      if type(k) == "string" then apps[k:upper()] = v end
    end
  end

  -- For telling a tap: nil, or the key held down: { at = when, used = another key or click came with it,
  -- lock = Option came with it (Right ⌘ only) }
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
          rcmd = { at = hs.timer.secondsSinceEpoch(), lock = e:getFlags().alt }
        else
          if rcmd and rcmd.lock and not rcmd.used then later(hs.caffeinate.lockScreen)
          elseif rcmd and tapped(rcmd) then later(nextWindow) end
          rcmd = nil
        end
      elseif (code == ALT or code == RALT) and rcmd and not rcmd.used then
        rcmd.lock = true
        if caps then caps.used = true end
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
      if app and first then later(toggle, app) end
      return true -- a key with no app does nothing
    end
    if raw & RCMD_DOWN ~= 0 and app then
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
