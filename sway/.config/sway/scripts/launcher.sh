#!/bin/bash
# Apps, PATH scripts and bookmarks. The login manager may not load ~/.profile
# for Wayland sessions, so load it here to get ~/.local/bin in PATH.

[[ -f ~/.profile ]] && . ~/.profile

exec rofi -show combi -modes combi \
    -combi-modes "drun#run#bookmarks:$HOME/.config/rofi/scripts/bookmarks-mode.sh" \
    -display-combi ""
