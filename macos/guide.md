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
