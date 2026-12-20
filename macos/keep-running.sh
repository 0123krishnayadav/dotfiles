#!/usr/bin/env bash
# keep-running.sh: keep the Mac running with the lid closed (no external display needed), screen off.
# Only while it runs: stopping it puts normal lid sleep back.
#
#   ./macos/keep-running.sh          in this terminal, until Ctrl+C (asks for your password)
#   ./macos/keep-running.sh toggle   in the background: start it (password dialog), or stop it if running
#   ./macos/keep-running.sh stop     stop the background one
#   ./macos/keep-running.sh off      put lid sleep back (if it was killed hard)
#   ./macos/keep-running.sh status   show whether lid sleep is off
#
# macOS only allows this through `pmset disablesleep 1`, which needs root. Closing the lid turns the
# built-in screen off; it also sends the display to sleep each time the lid closes, so nothing stays
# lit. On battery it gives up at 10% and lets the Mac sleep. Raycast runs `toggle`
# (optional/raycast/scripts/keep-running.sh).

set -u
LOW_BATTERY=10
PIDFILE=/var/run/keep-running.pid # written by the root background loop (not /tmp: root follows links there)
STOPFILE=/tmp/keep-running.stop # made by `stop` (no password needed): the loop sees it and exits
SELF="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"
SUDO=sudo
((EUID == 0)) && SUDO=

lid_closed() { ioreg -r -k AppleClamshellState -d 4 | grep -q '"AppleClamshellState" = Yes'; }
sleep_off() { pmset -g | grep -q 'SleepDisabled[[:space:]]*1'; }
running() { [[ -f $PIDFILE ]] && ps -p "$(cat "$PIDFILE")" >/dev/null 2>&1; }

restore() {
  $SUDO pmset -a disablesleep 0 && echo "Lid sleep back on"
  rm -f "$STOPFILE"
  if ((EUID == 0)); then rm -f "$PIDFILE"; fi
}

# The loop: runs until Ctrl+C, the stop file, or low battery. Every way out puts lid sleep back.
awake() {
  rm -f "$STOPFILE"
  $SUDO pmset -a disablesleep 1 || exit 1
  if [[ ${1:-} == background ]]; then echo $$ >"$PIDFILE"; fi # only now, so `start` reports On only once it is
  trap restore EXIT
  trap 'echo; exit' INT TERM HUP
  local was_closed=0 batt pct
  while true; do
    # Keep sudo's password cached, so putting lid sleep back later never waits on a prompt nobody sees
    [[ -n $SUDO ]] && sudo -n -v 2>/dev/null
    [[ -e $STOPFILE ]] && exit
    if lid_closed; then
      # Turn the display off once each time the lid closes
      ((was_closed)) || pmset displaysleepnow
      was_closed=1
    else
      was_closed=0
    fi
    batt=$(pmset -g batt)
    if [[ $batt == *"Battery Power"* ]] && pct=$(grep -Eo '[0-9]+%' <<<"$batt" | tr -d %) && ((pct <= LOW_BATTERY)); then
      echo "battery at $pct%: stopping"
      trap - EXIT
      restore
      lid_closed && pmset sleepnow
      exit
    fi
    sleep 2
  done
}

start() {
  if running; then echo "Already on: the Mac stays awake with the lid closed"; return; fi
  rm -f "$STOPFILE"
  # A macOS password dialog, then the loop runs as root in the background (output closed, so this returns)
  osascript -e "do shell script quoted form of \"$SELF\" & \" _loop >/dev/null 2>&1 &\" with administrator privileges" \
    >/dev/null || { echo "Cancelled"; exit 1; }
  for _ in {1..10}; do running && break; sleep 0.3; done
  if ! running; then echo "Didn't start (battery at $LOW_BATTERY% or less?): try ./macos/keep-running.sh in a terminal"; exit 1; fi
  echo "On: the Mac stays awake with the lid closed"
}

stop() {
  running || { echo "Not running"; return; }
  touch "$STOPFILE"
  for _ in {1..10}; do running || break; sleep 0.5; done
  if running; then echo "Didn't stop: run ./macos/keep-running.sh off"; return 1; fi
  echo "Off: closing the lid sleeps the Mac again"
}

case "${1:-}" in
  "") if running; then echo "Already on in the background: ./macos/keep-running.sh stop"; else awake; fi ;;
  _loop) awake background ;; # what `start` runs as root
  toggle) if running; then stop; else start; fi ;;
  start) start ;;
  stop) stop ;;
  off) if running; then stop; fi; restore ;; # restore anyway: it may have been killed hard
  status)
    if sleep_off; then echo "lid sleep OFF (Mac stays awake with the lid closed)"; else echo "lid sleep on (normal)"; fi
    if running; then echo "background loop running (pid $(cat "$PIDFILE"))"; fi ;;
  -h | --help) sed -n '2,14p' "$0" | sed 's/^# \{0,1\}//' ;;
  *) echo "unknown option: $1 (see ./macos/keep-running.sh --help)" >&2; exit 2 ;;
esac
