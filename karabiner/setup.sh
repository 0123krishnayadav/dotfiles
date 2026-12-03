# Karabiner (Caps Lock / Right ⌘ = Hyper): sourced by ../setup.sh

LINKS+=(karabiner .config/karabiner) # the folder: Karabiner replaces karabiner.json on save

karabiner_uninstall() {
  brew_remove --cask karabiner-elements
}
