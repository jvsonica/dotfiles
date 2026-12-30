#!/bin/bash
# Select a region, wait a second (e.g. to open a menu), then save and copy it

region=$(slurp) || exit 0
sleep 1

dir="$HOME/Pictures/screenshots"
file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"
mkdir -p "$dir"
grim -g "$region" "$file" && wl-copy --type image/png <"$file" &&
    notify-send -i "$file" "Screenshot copied" "$file"
