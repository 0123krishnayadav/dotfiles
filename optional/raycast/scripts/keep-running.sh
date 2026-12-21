#!/bin/bash
# Raycast script command: turn Keep Running on (password dialog) or off. While on, the Mac stays awake
# with the lid closed and the screen off. The work is in macos/keep-running.sh.
# @raycast.schemaVersion 1
# @raycast.title Keep Running
# @raycast.mode silent
# @raycast.packageName System

exec “$(dirname “$(readlink -f “$0”)“)/../../../macos/keep-running.sh” toggle # silent mode shows the last line