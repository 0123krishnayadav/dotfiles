-- Caps Lock + =: the focused window stays as it is; the other full-height windows on its screen (this
-- Space) share the room left and right of it in equal columns, full height, GAP px apart. Shorter
-- ones (dialogs, the Raycast launcher, a window you made short) are left alone. Each stays on the
-- side it's on now; if a side can't hold its windows, they all go to the other side if that's
-- roomier, and if nothing fits, they go back where they were and an alert says so. Only when you
-- press it. Beta.

local M = {}

local GAP = 8 -- px between windows (none at the screen's edges)
local MIN_W = 150 -- narrowest column worth making
local FULL = 0.9 -- "full height": at least this share of the screen's height (apps round sizes down)
local EQUAL = 24 -- the = key's code (where = is on a US keyboard, whatever the layout)

local function fullHeight(f, sf) return f.h >= sf.h * FULL end

-- Visible full-height standard windows on that screen, other than `focused`
local function others(focused, screen)
  local sf, full, list = screen:frame(), screen:fullFrame(), {}
  for _, w in ipairs(hs.window.orderedWindows()) do
    local s = w:screen()
    if w:id() ~= focused:id() and w:isStandard() and not w:isFullScreen() and s and s:id() == screen:id() then
      local f = w:frame()
      -- The whole screen's size, menu bar included: an overlay (Raycast has an invisible one)
      local overlay = math.abs(f.w - full.w) <= 2 and math.abs(f.h - full.h) <= 2
      if fullHeight(f, sf) and not overlay then table.insert(list, { win = w, f = f }) end
    end
  end
  return list
end

-- Set a frame and read back the width it got. A wider one may be an app's minimum width, or a
-- resize that hasn't landed yet (Brave resizes a moment later): look again a few times. All the
-- looking in one press shares WAIT seconds: the key taps stall while it waits
local WAIT = 0.3
local waitLeft = 0
local function setWidth(win, r)
  win:setFrame(r, 0)
  local got = win:frame().w
  while got > r.w + 2 and waitLeft > 0.001 do
    hs.timer.usleep(30000)
    waitLeft = waitLeft - 0.03
    got = win:frame().w
  end
  return got
end

-- Equal columns from x0 to x1; false if they don't fit. An app with a minimum width (Brave: 500 px)
-- keeps its size when the equal share is less: give it that and share the rest between the others,
-- which get at least MIN_W. `mins` (window id → the least width it took) carries what earlier tries
-- found, so the check below can say "doesn't fit" before anything moves, and a later try doesn't
-- find them again by resizing. It's only a floor: where the share is bigger, the window gets that
local function place(list, x0, x1, sf, mins)
  table.sort(list, function(a, b) return a.f.x < b.f.x end)
  local avail = x1 - x0 - GAP * (#list - 1)
  for _ = 1, #list + 1 do -- each pass can find one more
    -- The equal share, after giving each window whose floor is above it its floor
    local fixed, free, n, share = {}, avail, #list, 0
    repeat
      share = n > 0 and math.floor(free / n) or 0
      local more = false
      for _, e in ipairs(list) do
        local id = e.win:id()
        if not fixed[id] and mins[id] and mins[id] > share then
          fixed[id], free, n, more = true, free - mins[id], n - 1, true
        end
      end
    until not more
    if free < 0 or (n > 0 and share < MIN_W) then return false end
    local x, refused, unfixed = x0, false, n
    for i, e in ipairs(list) do
      local id = e.win:id()
      local w = fixed[id] and mins[id] or share
      if not fixed[id] then
        unfixed = unfixed - 1
        if unfixed == 0 then -- the last free column takes the pixels rounding left over
          local after = GAP * (#list - i)
          for j = i + 1, #list do after = after + mins[list[j].win:id()] end
          w = math.max(share, x1 - x - after)
        end
      end
      local got = setWidth(e.win, hs.geometry.rect(x, sf.y, w, sf.h))
      if got > w + 2 then mins[id], refused, w = got, true, got end
      x = x + w + GAP
    end
    if not refused then return x - GAP <= x1 + 2 end
  end
  return false
end

function M.evenOut()
  local focused = hs.window.focusedWindow()
  local screen = focused and focused:screen()
  if not screen then return end
  local sf, ff = screen:frame(), focused:frame()
  if not focused:isStandard() or not fullHeight(ff, sf) then
    hs.alert.show("Focus a full-height window first")
    return
  end
  local all = others(focused, screen)
  if #all == 0 then return end
  waitLeft = WAIT
  local left, right, mid = {}, {}, ff.x + ff.w / 2
  for _, e in ipairs(all) do
    table.insert(e.f.x + e.f.w / 2 < mid and left or right, e)
  end
  local lx1, rx0, sx1 = ff.x - GAP, ff.x + ff.w + GAP, sf.x + sf.w
  local lroom, rroom, mins = lx1 - sf.x, sx1 - rx0, {}
  local lok = #left == 0 or place(left, sf.x, lx1, sf, mins)
  local ok = lok and (#right == 0 or place(right, rx0, sx1, sf, mins))
  -- A side couldn't hold its windows: all of them on the other side, if that's the roomier one
  -- (squeezing them all into the side that just failed can't work)
  if not ok then
    local failedLeft = not lok
    if failedLeft and rroom > lroom then
      ok = place(all, rx0, sx1, sf, mins)
    elseif not failedLeft and lroom > rroom then
      ok = place(all, sf.x, lx1, sf, mins)
    end
  end
  if not ok then
    for _, e in ipairs(all) do e.win:setFrame(e.f, 0) end -- back where they were
    hs.alert.show("Not enough room beside this window")
  end
end

local E = hs.eventtap.event
local CAPS = E.rawFlagMasks.deviceRightControl -- app_keys.lua makes Caps Lock Right Control

-- A key tap, not hs.hotkey: app_keys.lua blocks every Caps Lock + key that isn't an app letter, and
-- this tap sees keys before it (see M.start). The key is always let through, for app_keys to block
-- (and so it knows Caps Lock wasn't tapped alone, which would be ⌘`). Plain Ctrl + = isn't taken:
-- VS Code zooms in with it. The work runs a moment later, not in here: by then app_keys has
-- blocked the key, so a slow run (it reads and resizes windows, on Hammerspoon's one thread) can't
-- hold the key up until macOS lets it through to the app as Ctrl + =
local function onKey(e)
  if e:getKeyCode() == EQUAL and e:rawFlags() & CAPS ~= 0
    and e:getProperty(E.properties.keyboardEventAutorepeat) == 0 then
    M.later = hs.timer.doAfter(0.1, M.evenOut)
  end
  return false
end

function M.start()
  -- A hung app answers each window call after this long, not macOS's 6 s (ring_dock.lua sets the
  -- same; set here too so this doesn't depend on it)
  hs.window.timeout(0.25)
  M.tap = hs.eventtap.new({ E.types.keyDown }, onKey):start()
  -- macOS switches off a tap that ever runs slow, and a tap that starts later sees keys first. So
  -- one watchdog turns both taps back on, app_keys' first: this one stays ahead and sees Caps Lock
  -- + = before app_keys blocks it. It takes over app_keys' own watchdog, which would restart its
  -- tap on its own and put it in front. Nothing is restarted while both are on (that could lose a
  -- key), or without Accessibility (they can't start then, and would log that every time)
  local keys = package.loaded.app_keys
  if keys and keys.watchdog then keys.watchdog:stop() end
  M.watchdog = hs.timer.doEvery(5, function()
    if not hs.accessibilityState() then return end
    if keys and keys.tap and not keys.tap:isEnabled() then
      keys.tap:start()
      M.tap:stop()
    end
    if not M.tap:isEnabled() then M.tap:start() end
  end)
end

return M
