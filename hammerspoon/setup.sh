# Hammerspoon (Caps Lock / Right ⌘ app keys, Dock ring): sourced by ../setup.sh

LINKS+=(hammerspoon .hammerspoon)

HS=/Applications/Hammerspoon.app/Contents/Frameworks/hs/hs # its command line; on PATH only with the brew cask

hammerspoon_link() { hammerspoon_local; }

# Open Hammerspoon and ask for Accessibility (only you can switch that on). Part of
# ./setup.sh permissions: a full run doesn't open it, it would wait on that click.
hammerspoon_permission() {
  local state
  if [[ ! -d /Applications/Hammerspoon.app ]]; then
    ok "Hammerspoon isn't installed, skipped"
    return
  fi
  state=$(hammerspoon_restart) || return 1
  if [[ "$state" != true ]]; then
    ask_permission Hammerspoon "com.apple.preference.security?Privacy_Accessibility" "Accessibility: turn on Hammerspoon"
    state=$(hammerspoon_restart) || return 1 # it only sees the permission after a restart
  fi
  if [[ "$state" != true ]]; then
    warn "Accessibility is still off for Hammerspoon: switch it on, then run ./setup.sh permissions again"
    return 1
  fi
  ok "Hammerspoon is on: Caps Lock + B/F/T/V open apps; Option+Space or a three-finger tap or click shows the Dock ring"
}

# This Mac's own settings, outside the repo: made once, never overwritten
hammerspoon_local() {
  local f="$HOME/.config/hammerspoon/local.lua"
  if [[ -f "$f" ]]; then ok "~/.config/hammerspoon/local.lua already there"; return; fi
  mkdir -p "$(dirname "$f")" && cat >"$f" <<'LUA'
-- This Mac's Hammerspoon settings (not in the dotfiles repo). After editing: menu bar icon → Reload Config.
return {
  -- Every link opens in this browser (Hammerspoon becomes the default browser). profile: optional,
  -- Chromium only, the last folder of "Profile Path" in chrome://version. Off while commented out.
  -- browser = { app = "Google Chrome", profile = "Profile 1" },
  -- Caps Lock or Right ⌘ + letter → app, on top of hammerspoon/apps.lua. false turns a letter off.
  apps = {
    -- M = "Mail",
    -- B = "Safari",
    -- V = false,
  },
}
LUA
  ok "made ~/.config/hammerspoon/local.lua for this Mac's own app hotkeys and browser"
}

# (Re)start Hammerspoon so it loads ~/.hammerspoon, and print whether it has Accessibility
# (true/false). Fails if its config doesn't load.
hammerspoon_restart() {
  local i out opened=0
  if pgrep -xq Hammerspoon; then
    osascript -e 'quit app "Hammerspoon"' >/dev/null
    for i in {1..20}; do pgrep -xq Hammerspoon || break; sleep 0.5; done
  fi
  # Right after a quit, macOS can refuse to open it again for a moment (error -600)
  for i in {1..5}; do
    open -a Hammerspoon 2>/dev/null && opened=1 && break
    sleep 1
  done
  ((opened)) || {
    warn "couldn't open Hammerspoon" >&2
    return 1
  }
  for i in {1..60}; do # up to 30 s: the first launch may wait on macOS asking to open it
    # </dev/null: or hs waits on stdin
    out=$("$HS" -q -t 2 -c 'return ringDock and tostring(hs.accessibilityState()) or "no config"' </dev/null 2>/dev/null)
    if [[ "$out" == true || "$out" == false ]]; then
      echo "$out"
      return
    fi
    sleep 0.5
  done
  warn "Hammerspoon's config didn't load (if macOS asked to open it, click Open and re-run): menu bar icon → Console shows why" >&2
  return 1
}

hammerspoon_check() {
  t "Hammerspoon" hammerspoon_config
}

# Hammerspoon loaded the repo's config (its hotkeys only work once it has Accessibility)
hammerspoon_config() {
  pgrep -xq Hammerspoon || {
    echo "Hammerspoon isn't running, skipped"
    return
  }
  [[ "$("$HS" -q -t 5 -c 'return ringDock ~= nil' </dev/null 2>&1)" == true ]] || { # </dev/null: or hs waits on stdin
    echo "config didn't load: menu bar icon → Console shows why"
    return 1
  }
}

hammerspoon_uninstall() {
  pgrep -xq Hammerspoon && osascript -e 'quit app "Hammerspoon"' >/dev/null
  brew_remove --cask hammerspoon
  if [[ -f "$HOME/.config/hammerspoon/local.lua" ]]; then ok "kept ~/.config/hammerspoon/local.lua (this Mac's own settings)"; fi
}
