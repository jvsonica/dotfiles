#!/bin/bash
# Window switcher. Rofi's own window mode only sees XWayland windows.

# "app id<TAB>icon" for every desktop entry, keyed by file name and StartupWMClass
desktop_icons() {
    local dirs dir files=()
    IFS=: read -ra dirs <<<"${XDG_DATA_HOME:-$HOME/.local/share}:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
    shopt -s nullglob
    for dir in "${dirs[@]}"; do files+=("$dir"/applications/*.desktop); done
    awk '
        function emit() { if (icon != "") { print id "\t" icon; if (class != "") print class "\t" icon } }
        FNR == 1 { emit(); icon = class = ""; id = FILENAME; sub(/.*\//, "", id); sub(/\.desktop$/, "", id) }
        /^\[/ { main = ($0 == "[Desktop Entry]") }
        main && /^Icon=/ { icon = substr($0, 6) }
        main && /^StartupWMClass=/ { class = substr($0, 16) }
        END { emit() }
    ' "${files[@]}" /dev/null
}

declare -A icons
while IFS=$'\t' read -r id icon; do
    # Earlier directories take precedence
    [[ -n "${icons[${id,,}]}" ]] || icons[${id,,}]=$icon
done < <(desktop_icons)

windows=$(swaymsg -t get_tree | jq -r '
    recurse(.nodes[]?)
    | select(.type == "workspace" and .name != "__i3_scratch") as $ws
    | $ws | recurse(.nodes[]?, .floating_nodes[]?)
    | select(.pid != null and (.app_id != null or .window_properties != null))
    | (.app_id // .window_properties.class // "unknown") as $app
    | "\(.id)\t\($app)\tws #\($ws.name) · \($app) · \(.name // "" | gsub("[\t\n]"; " "))"')
[[ -n "$windows" ]] || exit 0

index=$(while IFS=$'\t' read -r _ app label; do
    printf '%s\0icon\x1f%s\n' "$label" "${icons[${app,,}]:-application-x-executable}"
done <<<"$windows" | rofi -dmenu -i -p "" -format i -show-icons)
[[ -n "$index" && "$index" -ge 0 ]] || exit 0
swaymsg "[con_id=$(sed -n "$((index + 1))p" <<<"$windows" | cut -f1)] focus"
