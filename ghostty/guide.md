# Ghostty

`~/.config/ghostty` is linked to this folder. Everything is in `config.ghostty`: font, window size, Option as Alt, what happens on close.

**Change:** edit `config.ghostty`. All options with their docs: `ghostty +show-config --default --docs`.

**This Mac only (not committed):** put the settings in `~/.ghostty`, which is loaded last, so it wins.

**Apply:** `Cmd+Shift+,` reloads it. Some options (font, Option as Alt) only apply to new windows.

**Check:** `./setup.sh --check` validates the config.
