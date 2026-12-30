#!/usr/bin/env bash
#
# Rofi script-mode: exposes ~/.bookmarks.txt and ~/.config/bookmarks.txt
# (same format used by bookmarks.sh) as fuzzy-searchable rofi entries.
# See rofi-script(5) for the script mode protocol.

bookmarks_file=""
[[ -f ~/.bookmarks.txt ]] && bookmarks_file+=$(cat ~/.bookmarks.txt)
[[ -f ~/.config/bookmarks.txt ]] && bookmarks_file+=$'\n'$(cat ~/.config/bookmarks.txt)

if [[ "$ROFI_RETV" == "1" ]]; then
    [[ -n "$ROFI_INFO" ]] && coproc ( xdg-open "$ROFI_INFO" >/dev/null 2>&1 )
    exit 0
fi

# Nerd Font bookmark glyph, drawn in the same column as the app icons
icon="<span foreground='#CDD6F4'></span>"

while IFS=';' read -r name url; do
    [[ -z "$name" || -z "$url" ]] && continue
    echo -en "${name}\0icon\x1f${icon}\x1finfo\x1f${url}\n"
done <<< "$bookmarks_file"
