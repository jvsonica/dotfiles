#!/bin/bash
# Lock the screen with a random wallpaper

pgrep -u "$USER" -x swaylock >/dev/null && exit 0

image=$(find -L "$HOME/Pictures/wallpapers" -type f \
    \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' \) 2>/dev/null | shuf -n 1)
args=(--daemonize --color 24273a --ring-color f5a97f --key-hl-color a6da95
    --inside-color 24273acc --text-color cad3f5 --line-uses-inside)
[[ -f "$image" ]] && args+=(--image "$image" --scaling fill)

# Only swaylock-effects has the clock. Plain swaylock exits on unknown options,
# which would leave the screen unlocked.
if swaylock --help 2>&1 | grep -q -- '--clock'; then
    args+=(--clock --indicator --timestr '%H:%M' --datestr '%a, %d %b')
fi

exec swaylock "${args[@]}"
