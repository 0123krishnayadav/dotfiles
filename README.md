# dotfiles

My macOS setup: shell, editor, terminal, keyboard and app config, plus `setup.sh`, which sets up a new Mac from scratch. Each config file's comments explain that config; this README only covers what isn't in a file.

## New Mac

**On the old Mac first:** push this repo, and save these to a password manager or AirDrop them (never git): `~/.ssh/id_rsa` + `id_rsa.pub`, `~/.ssh/config.local` (your SSH hosts), `~/.zshrc.local` and `~/.gitconfig.local` if you have them, and a Raycast export (Raycast → Settings → Advanced → Export).

1. In Terminal: `xcode-select --install` (git and compilers).
2. Copy the SSH key and `config.local` into `~/.ssh/`, then `chmod 700 ~/.ssh && chmod 600 ~/.ssh/id_rsa ~/.ssh/config.local`. Check with `ssh -T git@github.com`.
3. Clone to exactly `~/dotfiles` (configs are symlinked into it, so don't move it) and run the setup:

   ```bash
   git clone git@github.com:0123krishnayadav/dotfiles.git ~/dotfiles
   ~/dotfiles/setup.sh
   ```

   It asks for your password and takes 15–30 minutes. It's safe to re-run: each step skips what's done, and it stops at the first failure. `./setup.sh --no-apps` skips the Brewfile's apps (everything else still runs), `./setup.sh --link` only links the configs, and `./setup.sh neovim` runs just that step (`./setup.sh --help` lists them all).
4. Open Ghostty and work through the list below.

## Uninstall

`./setup.sh --uninstall nvim lazygit` (any of the folders with a `setup.sh`) undoes that tool's part of the setup after asking once: it removes the tool's links and puts back the newest file each one replaced from `~/.settings-backup/`, removes what its setup added (Neovim's plugins, Claude Code's keys and hooks in `settings.json`; Oh My Zsh goes to the backup folder), and uninstalls its Brewfile apps. `./setup.sh --uninstall macos` puts each System Setting it changed back to macOS's default, and the Dock's apps back to how they were before `./setup.sh macos_settings`. Kept: your SSH keys and `config.local`, Claude Code itself, zsh as the login shell, apps you installed by hand, Spotlight's `⌘ Space` while Raycast is installed, and Ghostty when you run the uninstall from Ghostty (remove it from Terminal). Extras from [optional/](optional/README.md) say how to remove them in their own guide.

## Linux server

`server/setup.sh` gives a server a light version of the shell: this repo's zsh config with Oh My Zsh, plus `vim`, `tmux`, `fzf`, `zoxide`, `ripgrep`, `btop`, `jq` and `glow` from the system's package manager (glow from its GitHub release, checksum-checked, where the distro has none). No Homebrew, Neovim, lazygit or prompt theme (the prompt is `user@host:folder (branch)`). Debian/Ubuntu, Fedora or Arch, as root or a user with sudo.

```bash
git clone https://github.com/0123krishnayadav/dotfiles.git ~/dotfiles
~/dotfiles/server/setup.sh
```

Log in again afterwards. Safe to re-run.

## After setup.sh

- [ ] Optional steps: all three at once with `./setup.sh --optional`, or one at a time:
  - [ ] `./setup.sh claude_code` installs Claude Code; then sign in (`claude`)
  - [ ] `./setup.sh macos_settings` sets System Settings (key repeat, trackpad, dark mode, Dock, Finder, screenshots to ~/Documents/Screenshot + clipboard, no idle sleep while the lid is open; list in `macos/setup.sh`), then log out and back in
  - [ ] `./setup.sh permissions` opens each pane for Raycast and Hammerspoon; switch them on there. Hammerspoon test: tap Caps Lock alone and focus moves to the next window
- [ ] Work through [optional/](optional/README.md), step by step: Raycast (`⌘ Space`, `ter` alias, window aliases, File Actions), Rust, Bun, Node, apps, VS Code extensions
- [ ] `./setup.sh --check` passes, and `:checkhealth` in Neovim is clean (with Node installed)
- [ ] If VS Code's terminal shows boxes instead of icons: `xattr -d com.apple.quarantine ~/Library/Fonts/*Nerd*; killall fontd`, then restart VS Code

## What's inside

To change a tool's settings, read its folder's `guide.md`: which file holds what, how to apply a change, and where this Mac's own settings go.

| Folder | Tool | Installed to |
|---|---|---|
| `zsh/` | zsh + Oh My Zsh: aliases, key bindings, functions, Oh My Posh prompt | `~/.config/zsh` (via `ZDOTDIR` in `~/.zshenv`) |
| `ghostty/` | Ghostty, the terminal: font, window size, Option as Alt | `~/.config/ghostty` |
| `herdr/` | Herdr (run `herdr` in Ghostty): panes and tabs that keep running after you close the window, with tmux's keys: `Ctrl+B` then `%` side by side, `"` stacked, arrows to move, `c` new tab, `d` detach | `~/.config/herdr/config.toml` |
| `nvim/` | Neovim with [LazyVim](https://github.com/LazyVim/LazyVim): extras in `lazyvim.json`, plugins pinned in `lazy-lock.json`, VS Code's default dark theme in `colors/` (colors from `theme/`) | `~/.config/nvim` |
| `git/` | git config + global ignore, delta as pager | `~/.config/git` |
| `lazygit/` | lazygit with side-by-side delta diffs | `~/.config/lazygit` |
| `theme/` | VS Code's dark theme for Neovim, lazygit and its delta diffs (through bat's theme cache): every color once in `palette.lua`. After changing one, `nvim -l ~/.config/theme/build.lua` rewrites the other tools' files | `~/.config/theme`, `~/.config/bat/themes/dark2026.tmTheme` |
| `ssh/` | SSH defaults only (no hosts, no keys) | `~/.ssh/config` |
| `karabiner/` | Not installed: the old Caps Lock / Right ⌘ = Hyper config, kept in case (Hammerspoon does this now) | — |
| `hammerspoon/` | Hammerspoon: `Option+Space` or a three-finger trackpad tap or click shows the Dock in a ring at the pointer; point and click (how to use: top of `ring_dock.lua`). Caps Lock (or Right ⌘) + B/F/T/V open Brave, Finder, Ghostty, VS Code; Caps Lock or Right ⌘ tapped alone = ⌘` (next window) (letters in `apps.lua`; per Mac: `~/.config/hammerspoon/local.lua`). Optional default browser that opens every link in one browser and profile (`links.lua`, set in `local.lua`). Needs `./setup.sh permissions` once | `~/.hammerspoon` |
| `vscode/` | VS Code settings + keybindings | `~/Library/Application Support/Code/User` |
| `backup/` | `./backup/mac-backup.sh`: copies your home folder (not `~/Library`, caches, build output) to `/Volumes/T7/Mac Backup`, same layout as your home folder, merged with what's there (the Mac's files replace the drive's; files only on the drive stay). Not installed: run it from the repo | — |
| `macos/` | macOS System Settings (keyboard, trackpad, look, Dock, Finder, screenshots to ~/Documents/Screenshot + clipboard, `caffeinate` login item) and the permissions walk-through; `./macos/keep-running.sh` keeps it awake with the lid closed, screen off, until Ctrl+C (`toggle`: in the background, Raycast's **Keep Running**) | `defaults write`, run by `./setup.sh macos_settings` / `permissions` |
| `claude/` | Claude Code status line, sounds, and mods in `claude/mods/`: `helper-desk` (subagent band + `/helper-desk` panel), `cache-clock` (countdown before the prompt cache goes cold, `/cache-clock`). Auto-compact at 256k (Claude Code's `autoCompactWindow`, `/autocompact 150k` to change). Edit a mod and it reloads when the turn ends | `~/.claude/statusline-command.sh`, `~/.claude/sound.sh` + `statusLine`, `hooks`, `autoCompactWindow` and `env.CLAUDE_CODE_PLUGIN_DIRS` in `~/.claude/settings.json`, all by `claude/setup.sh` |
| `setup/` | The shared parts of `setup.sh`: helpers and commands (`lib.sh`), Homebrew and the Brewfile (`homebrew.sh`), `--check` (`check.sh`), `--uninstall` (`uninstall.sh`). Each tool's own part is its folder's `setup.sh` | — |
| `test/` | `Dockerfile`: the full shell setup (Brewfile formulas, Oh My Zsh, links, Neovim) on Ubuntu with Homebrew, to try the shell without a new Mac. How to run it: its header | — |
| `Brewfile` | CLI tools, apps and fonts the configs need (extras: [optional/](optional/README.md)) | `brew bundle` |

Everything is a symlink, so editing the live config edits this repo. Commit and push to back it up. Files that get replaced are moved to `~/.settings-backup/<timestamp>/` first. Machine-specific or secret settings go in `~/.zshrc.local` and `~/.gitconfig.local`, which are loaded automatically and never committed. When an app says "add this to `~/.zshrc`" (or `~/.zprofile`), that works too: zsh reads its config from the repo, but the repo's files also load those two when they exist. Move a line into the repo only if you want it on every Mac.

## Local settings

These optional files stay in your home directory, outside this repo:

| Tool | Local file |
|---|---|
| zsh | `~/.zshrc` (already loaded), or `~/.zshrc.local` |
| Git | `~/.gitconfig` (Git loads it automatically), or `~/.gitconfig.local` |
| Neovim | `~/.nvim.lua` (loaded after LazyVim's options and keymaps) |
| Ghostty | `~/.ghostty` |
| lazygit | `~/.lazygit.yml` (merged after the shared config in new shells) |
| SSH | `~/.ssh/config.local`: all hosts, IPs and users (loaded first because SSH's first value wins) |
| Hammerspoon | `~/.config/hammerspoon/local.lua`: app hotkeys to add, change or turn off, and the browser every link opens in (made by `./setup.sh`; menu bar icon → Reload Config) |

Put only this Mac's changes in these files. Restart the tool to apply them; Ghostty also supports `Cmd+Shift+,`. Apps using plain JSON (VS Code) have no equivalent include hook.

## Conventions

- One folder per tool. Nothing goes straight into `.zshrc`.
- XDG paths (`~/.config/<tool>`) over dotfiles in `$HOME`.
- New tool: add it to the `Brewfile`, give its folder a `setup.sh` (its `LINKS+=(...)`, `<tool>_uninstall` for what it installs beyond links, and `<tool>_link` / `<tool>_check` if it needs more), add the folder to `TOOLS` in `setup.sh`, and add a row above. If no config needs it, give it a guide folder in [optional/](optional/README.md) instead.
- After editing a config, run `./setup.sh --check`. Its header also says how to test `setup.sh` itself.
