#!/bin/bash
# Pick an entry from the clipboard history and copy it. Images show a preview.

previews="${XDG_RUNTIME_DIR:?}/cliphist-previews"
mkdir -p -m 700 "$previews"

list() {
    cliphist list | while IFS= read -r line; do
        if [[ "$line" =~ ^([0-9]+)$'\t'.*binary\ data.*(png|jpe?g|bmp|gif|webp) ]]; then
            # rofi only loads previews with an image extension
            preview="$previews/${BASH_REMATCH[1]}.${BASH_REMATCH[2]##*/}"
            [[ -s "$preview" ]] || printf '%s\n' "$line" | cliphist decode >"$preview"
            printf '%s\0icon\x1f%s\n' "$line" "$preview"
        else
            printf '%s\n' "$line"
        fi
    done
}

selected=$(list | rofi -dmenu -i -p "" -display-columns 2 -show-icons \
    -theme-str 'element-icon { size: 48px; } listview { lines: 8; }')
[[ -n "$selected" ]] && printf '%s\n' "$selected" | cliphist decode | wl-copy
