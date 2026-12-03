# SSH defaults (no hosts, no keys): sourced by ../setup.sh

LINKS+=(ssh/config .ssh/config)

# ssh rejects configs that are group/world-writable
ssh_link() {
  chmod 700 "$HOME/.ssh" && chmod 600 "$REPO/ssh/config"
}

ssh_uninstall() {
  local cfg="$HOME/.ssh/config"
  was_unlinked "$cfg" || return 0
  grep -qs 'config\.local' "$cfg" && return
  { echo 'Include ~/.ssh/config.local'; cat "$cfg" 2>/dev/null || true; } >"$cfg.new" && mv "$cfg.new" "$cfg" && chmod 600 "$cfg" &&
    ok "~/.ssh/config loads ~/.ssh/config.local, so your hosts still work; keys are kept"
}
