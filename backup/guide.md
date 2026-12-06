# Backup

`mac-backup.sh` copies your home folder to the backup drive, one way (Mac → drive). It never removes a file from the drive.

**Run:** plug in the drive, then from `~/dotfiles`: `./backup/mac-backup.sh`. With `-n` it only shows what it would do.

**Where:** `/Volumes/T7/Mac Backup`. Another drive or folder: `MAC_BACKUP_DEST="/Volumes/Other/Backup" ./backup/mac-backup.sh`. If the drive isn't mounted, it stops instead of filling the Mac's disk.

**Layout:** the drive gets the same folders and names as your home folder; the tool never adds a folder of its own. When a name is on both sides, folders are merged and the Mac's file replaces the drive's. Files that are only on the drive (an older backup's) stay. One exception: a file on one side and a folder of the same name on the other; the drive's is moved aside as `name-1` instead of being lost.

**Not copied:** `~/Library`, caches, toolchains (`.cargo`, `.rustup`, …), `node_modules`, `target`, `.venv`, and symlinks. The list is `EXCLUDES` in `mac-backup.sh`.

**Fast:** a file whose size and date haven't changed is skipped without being read, so a re-run only copies what's new or changed.

**Check:** `./backup/mac-backup.sh -n` right after a run prints `Would copy 0 new and 0 changed files`.
