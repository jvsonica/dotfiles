#!/bin/bash
# Window switcher. Rofi's own window mode only sees XWayland windows.

windows=$(swaymsg -t get_tree | jq -r '
    recurse(.nodes[]?)
    | select(.type == "workspace" and .name != "__i3_scratch") as $ws
    | $ws | recurse(.nodes[]?, .floating_nodes[]?)
    | select(.pid != null and (.app_id != null or .window_properties != null))
    | "\(.id)\t\($ws.name) · \(.app_id // .window_properties.class) · \(.name // "" | gsub("[\t\n]"; " "))"')

index=$(cut -f2- <<<"$windows" | rofi -dmenu -i -p "" -format i)
[[ -n "$index" && "$index" -ge 0 ]] || exit 0
swaymsg "[con_id=$(sed -n "$((index + 1))p" <<<"$windows" | cut -f1)] focus"
