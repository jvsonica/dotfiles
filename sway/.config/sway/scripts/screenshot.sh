#!/bin/bash
# Wrapper around flameshot, so its shortcuts work on sway like they did in the older
# X11 version. After selecting and annotating a region:
#   Ctrl+C  copies the screenshot to the clipboard
#   Ctrl+S  opens the save dialog
#   Esc     discards it
#
# Flameshot handles the keys itself, but on sway its copy never reaches the clipboard.
# flameshot-clipboard.py runs it and passes what it copies to wl-copy.
#
# The delay leaves a second to open a menu first.

flameshot="$HOME/.local/bin/flameshot"
exec ~/.config/sway/scripts/flameshot-clipboard.py "$flameshot" gui --delay 1000 "$@"
