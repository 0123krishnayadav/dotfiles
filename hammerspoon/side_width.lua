-- sideWidth("left", 40): the focused window, full height, 40% of its screen's width, against the left
-- (or right) edge. Raycast's `l`/`r` script commands call it (optional/raycast/scripts):
-- Raycast's own commands only do ¼ ⅓ ½ ⅔ ¾, and its custom sizes need Raycast Pro.

local GAP = 8 -- Raycast's window gap: 8 px between windows, none at the screen's edges

function sideWidth(side, pct) -- global, so `hs -c` can call it
  local win = hs.window.focusedWindow()
  local screen = win and win:screen()
  if not screen then return end
  local sf = screen:frame()
  local w = pct >= 100 and sf.w or math.floor(sf.w * pct / 100 - GAP / 2) -- half the gap: the other half is the next window's
  local x = side == "right" and sf.x + sf.w - w or sf.x
  win:setFrame({ x = x, y = sf.y, w = w, h = sf.h }, 0)
end
