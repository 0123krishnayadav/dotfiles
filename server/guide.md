# Server

`setup.sh` sets up a Linux server's shell: zsh with [zsh/](../zsh/guide.md), Oh My Zsh, and small tools from the system's package manager. It's separate from the Mac's setup; run it on the server:

```bash
git clone https://github.com/0123krishnayadav/dotfiles.git ~/dotfiles && ~/dotfiles/server/setup.sh
```

**Change the tools:** the `PACKAGES` list at the top of `setup.sh`.

**Change the shell:** in `zsh/`, same as on the Mac; on the server, `git pull` then `src`.

**glow version:** pinned with checksums; how to move to a new one is in the comment above `GLOW_VERSION`.
