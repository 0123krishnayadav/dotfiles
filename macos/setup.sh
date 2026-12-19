#!/usr/bin/env bash
# macOS System Settings and privacy permissions. Optional: a full ./setup.sh never runs these,
# only these commands do:
#
#   ./setup.sh macos_settings   set everything below    (same: ./macos/setup.sh)
#   ./setup.sh permissions      open each permission pane (same: ./macos/setup.sh permissions)
#   ./setup.sh --uninstall macos  put every setting below back to macOS's default
#
# Values are copied from the Mac this repo comes from. To add a setting: run `defaults read > a`,
# change it in System Settings, run `defaults read > b`, and `diff a b` shows the key to write here.

# System Settings. Re-running sets them all again, so it also puts the Dock back to the apps listed here.
macos_settings() {
  local d app tiles=()

  # Keyboard → Key repeat rate / Delay until repeat. Units of 15 ms, whole numbers only
  # (-int cuts 1.5 down to 1)
  defaults write NSGlobalDomain KeyRepeat -int 1         # 15 ms between repeats, faster than System Settings' fastest (2)
  defaults write NSGlobalDomain InitialKeyRepeat -int 20 # 300 ms before repeating starts (System Settings' shortest is 15)
  # Keyboard → Keyboard Shortcuts: ⌘Space (Spotlight, so Raycast can have it), ⌃Space and ⌃⌥Space (input sources)
  hotkey 64 1048576 false
  hotkey 60 262144 false
  hotkey 61 786432 false
  ok "keyboard: fast key repeat; ⌘Space, ⌃Space and ⌃⌥Space shortcuts off"

  # Trackpad → Tap to click, and Accessibility → Pointer Control → Trackpad Options. The built-in
  # trackpad and a Magic Trackpad each keep their own copy, so both are set.
  for d in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
    defaults write "$d" Clicking -bool true                 # Tap to click
    defaults write "$d" TrackpadScroll -bool true           # Use trackpad for scrolling
    defaults write "$d" TrackpadMomentumScroll -bool true   # Use inertia when scrolling
    defaults write "$d" Dragging -bool true                 # Use trackpad for dragging
    defaults write "$d" DragLock -bool true                 # Dragging style: With Drag Lock
    defaults write "$d" TrackpadThreeFingerDrag -bool false #   (not Three Finger Drag)
    defaults write "$d" FirstClickThreshold -int 0          # Click: Light (1 Medium, 2 Firm)
    defaults write "$d" SecondClickThreshold -int 0         #   … and the Force Click press
  done
  defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 3 # Tap to click (what System Settings wrote)
  defaults write NSGlobalDomain com.apple.trackpad.scrolling -float 0.5882      # Scroll speed slider
  ok "trackpad: light click, tap to click, scrolling with inertia, dragging with Drag Lock"

  # Appearance → Dark, Liquid Glass tinted 60%. Desktop & Dock → tiled windows without margins
  defaults write NSGlobalDomain AppleInterfaceStyle -string Dark
  defaults write NSGlobalDomain NSGlassTintAmount -float 0.6
  defaults write NSGlobalDomain NSGlassBuddyTintAmount -float 0.6
  defaults write NSGlobalDomain NSGlassEverEditedInBuddy -bool true
  defaults write com.apple.WindowManager EnableTiledWindowMargins -bool false
  ok "look: dark, 60% glass tint, no gaps between tiled windows"

  # Dock: hides until the pointer reaches it, on the left, only these apps (ones not installed are skipped),
  # and no "recent apps" section (macOS otherwise adds the last few apps you opened)
  defaults write com.apple.dock autohide -bool true
  defaults write com.apple.dock orientation -string left
  defaults write com.apple.dock show-recents -bool false
  defaults write com.apple.dock minimize-to-application -bool true # Desktop & Dock → Minimize windows into application icon
  defaults write com.apple.dock expose-group-apps -bool true       # Desktop & Dock → Mission Control → Group windows by application
  for app in /System/Applications/Apps.app "/Applications/Brave Browser.app" "/Applications/Visual Studio Code.app" \
    "/System/Applications/App Store.app" "/System/Applications/System Settings.app"; do
    [[ -d "$app" ]] && tiles+=("<dict><key>tile-data</key><dict><key>file-data</key><dict><key>_CFURLString</key><string>file://${app// /%20}/</string><key>_CFURLStringType</key><integer>15</integer></dict></dict><key>tile-type</key><string>file-tile</string></dict>")
  done
  [[ -f "$DOCK_BEFORE" ]] || { mkdir -p "$(dirname "$DOCK_BEFORE")" && defaults export com.apple.dock "$DOCK_BEFORE"; }
  defaults write com.apple.dock persistent-apps -array "${tiles[@]}"
  ok "Dock: auto-hide, on the left, ${#tiles[@]} apps, no recent apps, minimize into the app's icon; Mission Control groups windows by app"

  # Finder: list view, searching searches the current folder (not the whole Mac), and new
  # windows open your home folder
  defaults write com.apple.finder FXPreferredViewStyle -string Nlsv
  defaults write com.apple.finder FXDefaultSearchScope -string SCcf
  defaults write com.apple.finder NewWindowTarget -string PfHm
  defaults write com.apple.finder ShowPathbar -bool true                     # View → Show Path Bar
  defaults write com.apple.finder _FXSortFoldersFirst -bool true             # Settings → Advanced → Keep folders on top: In windows
  defaults write com.apple.finder _FXSortFoldersFirstOnDesktop -bool true    #   … and On Desktop
  defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false # no warning when changing a file extension
  defaults write com.apple.finder FXRemoveOldTrashItems -bool true           # remove items from the Trash after 30 days
  defaults write com.apple.finder ShowRecentTags -bool false                 # Settings → Sidebar → Recent Tags off
  ok "Finder: list view, path bar, folders on top, no Recent Tags in the sidebar, search the current folder, new windows open your home folder"

  # Screenshots (⌘⇧3, ⌘⇧4, ⌘⇧5) are saved to ~/Documents/Screenshot. macOS can't also put them on
  # the clipboard: Hammerspoon (hammerspoon/screenshot_clip.lua) copies each new one there.
  # No floating thumbnail: macOS only writes the file once it's gone, ~5 s later
  mkdir -p "$HOME/Documents/Screenshot"
  defaults write com.apple.screencapture location -string "$HOME/Documents/Screenshot"
  defaults write com.apple.screencapture show-thumbnail -bool false
  # Save a file, never clipboard-only (an old version of this script set that, and it stuck)
  defaults write com.apple.screencapture target -string file
  defaults write com.apple.screencapture target-screenshot -string file
  ok "screenshots: saved to ~/Documents/Screenshot, and copied to the clipboard by Hammerspoon"

  # Never idle-sleep (replaces Amphetamine): a login item runs `caffeinate -i` and launchd restarts it
  # if it dies. Closing the lid still sleeps, and the display still turns off (and locks) when idle.
  mkdir -p "$(dirname "$CAFFEINATE_PLIST")"
  cat >"$CAFFEINATE_PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$CAFFEINATE_LABEL</string>
  <key>ProgramArguments</key><array><string>/usr/bin/caffeinate</string><string>-i</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
</dict></plist>
PLIST
  launchctl bootout "gui/$(id -u)/$CAFFEINATE_LABEL" 2>/dev/null
  launchctl bootstrap "gui/$(id -u)" "$CAFFEINATE_PLIST"
  ok "sleep: the Mac stays awake while the lid is open (caffeinate -i from login)"

  # Apply what can be applied now: restart the Dock and Finder, reload keyboard shortcuts
  killall Dock Finder 2>/dev/null
  /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u 2>/dev/null
  warn "log out and back in for key repeat, trackpad and dark mode"
}

# hotkey ID MODIFIERS true|false: turn a Space-key shortcut in Keyboard Shortcuts on or off (49 = Space)
hotkey() {
  defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add "$1" \
    "<dict><key>enabled</key><$3/><key>value</key><dict><key>parameters</key><array><integer>32</integer><integer>49</integer><integer>$2</integer></array><key>type</key><string>standard</string></dict></dict>"
}

DOCK_BEFORE="$HOME/.settings-backup/dock-before-macos-settings.plist"
CAFFEINATE_LABEL="com.dotfiles.caffeinate"
CAFFEINATE_PLIST="$HOME/Library/LaunchAgents/$CAFFEINATE_LABEL.plist"

macos_uninstall() {
  local d k
  defaults delete NSGlobalDomain KeyRepeat 2>/dev/null
  defaults delete NSGlobalDomain InitialKeyRepeat 2>/dev/null
  if [[ -d /Applications/Raycast.app ]]; then
    warn "Raycast is installed, so Spotlight's ⌘Space stays off (Raycast uses it)"
  else
    hotkey 64 1048576 true
  fi
  hotkey 60 262144 true
  hotkey 61 786432 true
  for d in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
    for k in Clicking TrackpadScroll TrackpadMomentumScroll Dragging DragLock TrackpadThreeFingerDrag \
      FirstClickThreshold SecondClickThreshold; do
      defaults delete "$d" "$k" 2>/dev/null
    done
  done
  defaults -currentHost delete NSGlobalDomain com.apple.mouse.tapBehavior 2>/dev/null
  for k in com.apple.trackpad.scrolling AppleInterfaceStyle NSGlassTintAmount NSGlassBuddyTintAmount NSGlassEverEditedInBuddy; do
    defaults delete NSGlobalDomain "$k" 2>/dev/null
  done
  defaults delete com.apple.WindowManager EnableTiledWindowMargins 2>/dev/null
  for k in autohide orientation show-recents minimize-to-application expose-group-apps; do defaults delete com.apple.dock "$k" 2>/dev/null; done
  if [[ -f "$DOCK_BEFORE" ]] && defaults write com.apple.dock persistent-apps "$(plutil -extract persistent-apps xml1 -o - "$DOCK_BEFORE")"; then
    rm "$DOCK_BEFORE"
    ok "Dock apps put back as they were before ./setup.sh macos_settings"
  else
    ok "Dock apps kept (no copy from before ./setup.sh macos_settings)"
  fi
  for k in FXPreferredViewStyle FXDefaultSearchScope NewWindowTarget ShowPathbar _FXSortFoldersFirst \
    _FXSortFoldersFirstOnDesktop FXEnableExtensionChangeWarning FXRemoveOldTrashItems ShowRecentTags; do
    defaults delete com.apple.finder "$k" 2>/dev/null
  done
  defaults delete com.apple.screencapture location 2>/dev/null
  defaults delete com.apple.screencapture show-thumbnail 2>/dev/null
  defaults delete com.apple.screencapture target 2>/dev/null
  defaults delete com.apple.screencapture target-screenshot 2>/dev/null
  launchctl bootout "gui/$(id -u)/$CAFFEINATE_LABEL" 2>/dev/null
  rm -f "$CAFFEINATE_PLIST"
  killall Dock Finder 2>/dev/null
  /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u 2>/dev/null
  ok "System Settings back to macOS's defaults (screenshots: Desktop; idle sleep allowed again)"
  warn "log out and back in for key repeat, trackpad and light mode"
}

# Privacy permissions can't be scripted: macOS only takes them from a click. This opens each
# app (it shows up in the list once it has run) and the pane, then waits for Enter.
permissions() {
  local sec="com.apple.preference.security"
  ask_permission Raycast "$sec?Privacy_Accessibility" "Accessibility: turn on Raycast"
  hammerspoon_permission # in hammerspoon/setup.sh: it also restarts Hammerspoon to load it
}

# ask_permission APP PANE WHAT: skipped when the app isn't installed
ask_permission() {
  if [[ ! -d "/Applications/$1.app" ]]; then
    ok "$1 isn't installed, skipped"
    return
  fi
  open -a "$1"
  open "x-apple.systempreferences:$2"
  printf '    %s. Press Enter when done ' "$3"
  read -r 2>/dev/null </dev/tty || echo # no keyboard (not run from a terminal): don't wait
}

# Run on its own: hand over to setup.sh, which has the helpers these use (ok, warn, step)
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then exec "$(dirname "$0")/../setup.sh" "${@:-macos_settings}"; fi
