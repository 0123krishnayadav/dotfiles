# Herdr: sourced by ../setup.sh

# The file only: Herdr keeps its sockets and session in that folder
LINKS+=(herdr/config.toml .config/herdr/config.toml)

herdr_check() {
  t "Herdr keys" herdr_check_config
}

# Checks a copy of the repo's file under a temp HOME, whatever ~/.config holds
herdr_check_config() {
  local tmp
  tmp=$(mktemp -d)
  mkdir -p "$tmp/.config/herdr"
  cp "$REPO/herdr/config.toml" "$tmp/.config/herdr/"
  HOME=$tmp XDG_CONFIG_HOME=$tmp/.config herdr config check
  local rc=$?
  rm -rf "$tmp"
  return $rc
}

herdr_uninstall() {
  brew_remove --formula herdr
}
