# ./setup.sh --uninstall TOOL...: sourced by ../setup.sh. Undoes a tool's part of setup: removes its
# links and puts back the newest backup of each replaced file from ~/.settings-backup, then runs its
# <tool>_uninstall (settings, data and apps it installed).

UNLINKED=

uninstall_tools() {
  local tool reply
  if (($# == 0)); then
    echo "Usage: ./setup.sh --uninstall TOOL... (one or more of: ${TOOLS[*]})"
    return 1
  fi
  for tool in "$@"; do
    [[ " ${TOOLS[*]} " == *" $tool "* ]] || {
      warn "no tool called $tool (tools: ${TOOLS[*]})"
      return 1
    }
  done
  printf 'Uninstall %s? Apps from its Brewfile line are removed too. [y/N] ' "$*"
  read -r reply 2>/dev/null </dev/tty || reply=n
  [[ "$reply" == [yY]* ]] || {
    echo "Cancelled, nothing changed"
    return 1
  }
  for tool in "$@"; do step "Uninstall $tool" uninstall_tool "$tool"; done
}

uninstall_tool() {
  local tool="$1" i links
  links=()
  while IFS= read -r -d '' i; do links+=("$i"); done < <(
    LINKS=()
    source "$REPO/$tool/setup.sh"
    ((${#LINKS[@]} == 0)) || printf '%s\0' "${LINKS[@]}"
  )
  for ((i = 0; i < ${#links[@]}; i += 2)); do unlink_restore "$REPO/${links[i]}" "$HOME/${links[i + 1]}"; done
  if declare -F "${tool}_uninstall" >/dev/null; then "${tool}_uninstall" || return 1; fi
}

unlink_restore() {
  local src="$1" dst="$2" rel newest="" f
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    rm "$dst" && ok "removed $(tilde "$dst")" && UNLINKED+="$dst"$'\n'
  elif [[ -e "$dst" || -L "$dst" ]]; then
    ok "$(tilde "$dst") isn't a link into the repo, left alone"
    return
  fi
  rel="${dst#"$HOME"/}"
  for f in "$HOME"/.settings-backup/*/"$rel"; do [[ -e "$f" || -L "$f" ]] && newest="$f"; done
  [[ -n "$newest" ]] && mv "$newest" "$dst" && ok "put back $(tilde "$dst") from $(tilde "$newest")"
  return 0
}

was_unlinked() { [[ $'\n'"$UNLINKED" == *$'\n'"$1"$'\n'* ]]; }

brew_remove() {
  local kind="$1" name out
  shift
  for name in "$@"; do
    if brew list "$kind" "$name" >/dev/null 2>&1; then
      if out=$(brew uninstall "$kind" "$name" 2>&1); then
        ok "uninstalled $name"
      else
        warn "couldn't uninstall $name, it's still installed: $(tail -1 <<<"$out")"
      fi
    elif [[ "$kind" == --cask ]]; then
      ok "$name wasn't installed by Homebrew, left alone (if it's in /Applications, remove it by hand)"
    else
      ok "$name isn't installed"
    fi
  done
}
