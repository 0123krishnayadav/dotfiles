# Theme (dark2026)

VS Code's default dark theme for Neovim, lazygit, delta and bat. `~/.config/theme` is linked to this folder.

**Change a color:** only in `palette.lua` (each color is named once). Then:

```bash
nvim -l ~/.config/theme/build.lua   # rewrites lazygit.yml, delta.gitconfig and dark2026.tmTheme
./setup.sh --link                    # rebuilds bat's theme cache, which delta reads
```

Don't edit `lazygit.yml`, `delta.gitconfig` or `dark2026.tmTheme` by hand: `build.lua` overwrites them.

**Apply:** restart Neovim and lazygit.

**Check:** `./setup.sh --check` (the generated files match `palette.lua`, and delta finds the theme).
