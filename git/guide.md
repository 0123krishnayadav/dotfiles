# git

`~/.config/git` is linked to this folder.

| To change | Edit |
|---|---|
| Name, email, aliases, delta (diff pager) | `config` |
| Files ignored in every repo | `ignore` |

**This Mac only (not committed):** `~/.gitconfig.local`, loaded last. Use it for another email or anything private; this repo is public.

**Apply:** right away, nothing to reload.

**Check:** `git config --list --show-origin | grep -v '^file:/Library'` shows each value and the file it comes from.
