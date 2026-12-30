#!/bin/bash
# Lock the screen, using the image betterlockscreen prepared if there is one

pgrep -u "$USER" -x swaylock >/dev/null && exit 0

image="$HOME/.cache/betterlockscreen/current/lock_resize.png"
args=(--daemonize --color 24273a --ring-color f5a97f --key-hl-color a6da95
    --inside-color 24273acc --text-color cad3f5 --line-uses-inside)
[[ -f "$image" ]] && args+=(--image "$image" --scaling fill)

exec swaylock "${args[@]}"
