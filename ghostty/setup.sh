# Ghostty: sourced by ../setup.sh

LINKS+=(ghostty .config/ghostty)

ghostty_check() {
  # XDG_CONFIG_HOME=$REPO makes it read ghostty/ in the repo, whatever ~/.config holds
  t "Ghostty" env XDG_CONFIG_HOME="$REPO" /Applications/Ghostty.app/Contents/MacOS/ghostty +validate-config
}

ghostty_uninstall() {
  if [[ "${TERM_PROGRAM:-}" == ghostty ]]; then
    warn "Ghostty is running this script, so it's kept (removing it would close this window): run brew uninstall --cask ghostty from Terminal"
    return
  fi
  brew_remove --cask ghostty
}
