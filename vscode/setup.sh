# VS Code: sourced by ../setup.sh

LINKS+=(
  vscode/settings.json "Library/Application Support/Code/User/settings.json"
  vscode/keybindings.json "Library/Application Support/Code/User/keybindings.json"
)

vscode_uninstall() {
  brew_remove --cask visual-studio-code
}
