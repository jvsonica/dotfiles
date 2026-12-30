#!/bin/bash
# Set a random wallpaper from the pool

image=$(find -L "$HOME/Pictures/wallpapers/pool" -type f | shuf -n 1)
[[ -n "$image" ]] && swaymsg "output * bg \"$image\" fill"
