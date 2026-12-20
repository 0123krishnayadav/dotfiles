# macOS System Settings

`setup.sh` writes System Settings with `defaults write`: key repeat, trackpad, dark mode, Dock, Finder, screenshots, and a login item (`~/Library/LaunchAgents/com.dotfiles.caffeinate.plist`) running `caffeinate -i` so the Mac never idle-sleeps while the lid is open. Nothing is linked. It only runs when asked: `./setup.sh macos_settings`.

**Change a setting:** edit its line in `macos_settings()` in `setup.sh`, then also its line in `macos_uninstall()`, which puts each one back to macOS's default.

**Add a setting** (find its key):

```bash
defaults read > /tmp/a     # before
# change it in System Settings
defaults read > /tmp/b     # after
diff /tmp/a /tmp/b         # the key to write
```

**Dock apps:** the list in `macos_settings()` (apps that aren't installed are skipped).

**Apply:** `./setup.sh macos_settings` (restarts the Dock and Finder). Key repeat, trackpad and dark mode need a log out and back in.

**Undo all:** `./setup.sh --uninstall macos`.

Privacy permissions can't be scripted: `./setup.sh permissions` opens each pane.

**Keep Running (lid closed):** `./macos/keep-running.sh` (asks for your password) keeps the Mac running with the lid shut and the screen off, no external display needed, until Ctrl+C. `toggle` runs it in the background instead (a password dialog; run `toggle` again to stop), which is what Raycast's **Keep Running** does. It uses `pmset disablesleep 1` and puts it back when it stops, and on battery stops at 10%. If it was killed hard: `./macos/keep-running.sh off`; `status` shows which is on.
