#!/bin/bash
# Raycast script command: type r, space, a number, Enter → the focused window, full height, that % of
# the screen's width against the right edge. Hammerspoon does the resize (hammerspoon/side_width.lua).
# @raycast.schemaVersion 1
# @raycast.title Right Width
# @raycast.mode silent
# @raycast.packageName Window
# @raycast.argument1 { "type": "text", "placeholder": "%" }

pct=0
if [[ "$1" =~ ^[0-9]{1,3}$ ]]; then pct=$((10#$1)); fi # 10#: 08 is 8, not bad octal
if ((pct < 10 || pct > 100)); then
  echo "Type a number from 10 to 100" # silent mode shows the last line
  exit 1
fi
# </dev/null: or hs waits on stdin
exec /Applications/Hammerspoon.app/Contents/Frameworks/hs/hs -q -t 2 -c "sideWidth(\"right\", $pct)" </dev/null
