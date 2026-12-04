# Neovim (LazyVim)

`~/.config/nvim` is linked to this folder. LazyVim gives the defaults; these files change them.

| To change | Edit |
|---|---|
| Options (`vim.opt`, LazyVim flags) | `lua/config/options.lua` |
| Key mappings | `lua/config/keymaps.lua` |
| Autocommands | `lua/config/autocmds.lua` |
| Plugin settings, extra plugins | `lua/plugins/user.lua` (or a new file in `lua/plugins/`) |
| Language support (extras) | `:LazyExtras` in Neovim, which writes `lazyvim.json` |
| Colors | `theme/palette.lua` (see [theme/guide.md](../theme/guide.md)), not `colors/` |

**Plugin versions** are pinned in `lazy-lock.json`. `:Lazy update` updates them and rewrites it; commit it to keep the versions.

**Apply:** restart Neovim. `Space` shows every key mapping.

**Check:** `./setup.sh --check` (Neovim starts without errors), and `:checkhealth`.
