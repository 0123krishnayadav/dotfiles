#!/usr/bin/env bash
# mac-backup.sh: copy your home folder to the backup drive, one way (Mac -> drive). It never
# removes a file from the drive.
#
#   ./backup/mac-backup.sh      back up ~ to "/Volumes/T7/Mac Backup"
#   ./backup/mac-backup.sh -n   only show what it would do
#   MAC_BACKUP_DEST="/Volumes/Other/Backup" ./backup/mac-backup.sh   another drive or folder
#
# The drive gets the same folders and names as ~. When a name is on both sides:
#   folders are merged; the Mac's file replaces the drive's (unless the content is the same);
#   files only on the drive stay. Only when one side has a file and the other a folder of the
#   same name is the drive's moved aside as name-1, so nothing on the drive is lost.
# Fast on re-runs: a file whose size and date haven't changed is skipped without being read,
# and only files that differ in size or date are compared byte for byte.
# Not copied: symlinks (their targets are copied where they live) and the list in EXCLUDES.

set -u

DEST="${MAC_BACKUP_DEST:-/Volumes/T7/Mac Backup}"
DRY=0
case "${1:-}" in
  -n | --dry-run) DRY=1 ;;
  -h | --help) sed -n '2,16p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
  "") ;;
  *) echo "unknown option: $1 (see ./backup/mac-backup.sh --help)" >&2; exit 2 ;;
esac

# Rebuildable or machine-only: apps' data, caches, toolchains, build output. A leading / means
# only that folder in ~.
EXCLUDES=(
  /Library/ /Applications/ /.Trash/ /.cache/ /.colima/ /.docker/ /.homebrew/
  /.cargo/ /.rustup/ /.bun/ /.oh-my-zsh/ /.vscode/ /.local/bin/ /.local/state/
  /.local/share/claude/ /.local/share/fnm/ /.local/share/nvim/ /.local/share/GitKrakenCLI/
  node_modules/ target/ .venv/ venv/ __pycache__/ .DS_Store '._*'
)
# --modify-window: exFAT drives store file times less precisely than macOS
RSYNC=(rsync -t --modify-window=1 "${EXCLUDES[@]/#/--exclude=}")

# Refuse to run when the drive isn't connected: the folder would land on the Mac's own disk.
# A mounted drive is on another device than /Volumes; a leftover empty folder isn't.
if [[ "$DEST" == /Volumes/* ]]; then
  vol="/Volumes/$(cut -d/ -f3 <<<"$DEST")"
  if [[ ! -d "$vol" || "$(stat -f %d "$vol")" == "$(stat -f %d /Volumes)" ]]; then
    echo "$vol isn't connected" >&2
    exit 1
  fi
fi
((DRY)) || mkdir -p "$DEST" || exit 1

plan="$(mktemp)" list="$(mktemp)"
trap 'rm -f "$plan" "$list"' EXIT

quiet() { grep -v 'skipping non-regular file' >&2; } # symlinks and sockets

# Move the drive's item aside as name-1.ext (or -2, ...), a name that's free on both sides
keep_old() {
  local p="$1" dir base ext="" n=1 new
  dir="$(dirname "$p")" base="$(basename "$p")"
  if [[ "$base" == ?*.* ]]; then ext=".${base##*.}" base="${base%.*}"; fi
  while new="$dir/$base-$n$ext"; [[ -e "$DEST/$new" || -e "$HOME/$new" ]]; do n=$((n + 1)); done
  new="${new#./}"
  echo "file/folder clash: $p (the drive's one is now $(basename "$new"))"
  ((DRY)) || mv "$DEST/$p" "$DEST/$new"
  kept=$((kept + 1))
}

echo "Comparing ~ with $DEST ..."
"${RSYNC[@]}" -rn --out-format='%i|%n' "$HOME/" "$DEST/" >"$plan" 2> >(quiet)
status=$? # e.g. 23 when a folder can't be read: the rest is still copied

kept=0 same=0 new=0 changed=0
while IFS='|' read -r flags path; do
  path="${path%/}" src="$HOME/$path" dst="$DEST/$path"
  case "$flags" in
    cd+++*) [[ -e "$dst" && ! -d "$dst" ]] && keep_old "$path" ;; # a file where the Mac has a folder
    ?f+++*)
      [[ -d "$dst" ]] && keep_old "$path" # a folder where the Mac has a file
      new=$((new + 1)) && echo "./$path" >>"$list" ;; # ./ so a name starting with # isn't a comment
    ?f*)
      if [[ -f "$dst" && -f "$src" ]] &&
        [[ "$(stat -f %z "$src")" == "$(stat -f %z "$dst")" ]] && cmp -s "$src" "$dst"; then
        ((DRY)) || touch -r "$src" "$dst" # same content: match the date so the next run skips it
        same=$((same + 1))
        continue
      fi
      if [[ -e "$dst" ]]; then changed=$((changed + 1)); else new=$((new + 1)); fi # -n into a new folder
      echo "./$path" >>"$list" ;;
  esac
done <"$plan"

if ((DRY)); then
  echo "Would copy $new new and $changed changed files; $kept file/folder clashes."
  exit "$status"
fi
if [[ -s "$list" ]]; then
  "${RSYNC[@]}" --files-from="$list" --out-format='%n' "$HOME/" "$DEST/" 2> >(quiet) | grep -v '/$'
  rc=${PIPESTATUS[0]}
  ((rc == 0)) || status=$rc
fi
echo "Copied $new new and $changed changed files; $kept file/folder clashes; $same were already the same."
((status == 0)) || echo "rsync reported a problem (exit $status): see the lines above" >&2
exit "$status"
