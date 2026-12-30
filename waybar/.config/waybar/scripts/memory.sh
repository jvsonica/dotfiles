#!/bin/bash
# Memory usage percentage for waybar.
#   --details  print the numbers of `free -h`
#   --popup    toggle a popup with the details

case "$1" in
    --details)
        free -m | awk '
            function size(m) { return m >= 1024 ? sprintf("%.1f GB", m / 1024) : m " MB" }
            function row(name, m) { printf "%-10s %9s\n", name, size(m) }
            $1 == "Mem:" {
                row("Used", $3); row("Free", $4); row("Cached", $6)
                row("Available", $7); row("Total", $2)
            }
            $1 == "Swap:" { print ""; row("Swap used", $3); row("Swap total", $2) }'
        ;;
    --popup)
        popup="$(dirname "$0")/popup.py"
        pkill -f "^/usr/bin/python3 $popup $0" || exec /usr/bin/python3 "$popup" "$0" --details
        ;;
    *)
        free -m | awk '$1 == "Mem:" { printf "%3d\n", ($2 - $7) * 100 / $2 }'
        ;;
esac
