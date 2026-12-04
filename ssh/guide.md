# SSH

Only `~/.ssh/config` is linked here, with defaults for every host (key, keychain, keep-alive). No hosts and no keys: this repo is public.

**Add a host:** in `~/.ssh/config.local` (never committed). It's read first, so it wins over the defaults:

```
Host myserver
  HostName 203.0.113.10
  User me
```

**Change a default:** edit `Host *` in `config`.

**Apply:** right away, on the next `ssh`.

**Check:** `ssh -G myserver` prints the settings SSH would use.
