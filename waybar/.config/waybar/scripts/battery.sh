#!/bin/bash
# Battery details for waybar; the bar itself uses waybar's own battery module.
#   --details  print status, time left, power, charge, health and other devices
#   --popup    toggle a popup with the details

export LC_ALL=C
scripts=$(dirname "$0")
battery=/sys/class/power_supply/BAT0

row() { printf '%-15s %12s\n' "$1" "$2"; }

# div <a> <b> <printf format>
div() { awk -v a="$1" -v b="$2" -v format="$3" 'BEGIN { printf format, b ? a / b : 0 }'; }

# UPower averages the power draw, so its estimate jumps around less than
# charge / current. It has none for a while after (un)plugging.
time_left() {
    local time
    time=$(upower -i /org/freedesktop/UPower/devices/battery_BAT0 |
        awk -v key="time to $1:" 'index($0, key) { print $(NF - 1), $NF }')
    echo "${time:-...}"
}

details() {
    local status now full design voltage current
    status=$(<"$battery/status")
    now=$(<"$battery/charge_now")
    full=$(<"$battery/charge_full")
    design=$(<"$battery/charge_full_design")
    voltage=$(<"$battery/voltage_now")
    current=$(<"$battery/current_now")

    # Plugged in, but full or held at the charge limit
    [[ "$status" == "Not charging" ]] && status="Plugged in"
    row "Status" "$status"
    case "$status" in
        Discharging) row "Time left" "$(time_left empty)" ;;
        Charging) row "Time to full" "$(time_left full)" ;;
    esac
    row "Power" "$(div "$((${current#-} * (voltage / 1000)))" 1e9 '%.1f W')"
    row "Profile" "$(powerprofilesctl get)"

    echo
    row "Charge" "$(div "$now" 1e6 '%.1f') / $(div "$full" 1e6 '%.1f Ah')"
    row "Health" "$(div "$((full * 100))" "$design" '%.0f%%')"
    row "Cycles" "$(<"$battery/cycle_count")"
    row "Temperature" "$(($(<"$battery/temp") / 10)) C"

    # Wireless devices, only when connected
    local separator=$'\n' name level
    while IFS=$'\t' read -r name level; do
        printf '%s' "$separator"
        separator=
        # Same width as row, with more room for the name
        printf '%-20s %7s\n' "${name:0:20}" "$level"
    done < <("$scripts/battery-peripherals.sh"; "$scripts/battery-jabra.sh")
}

case "$1" in
    --details)
        details
        ;;
    --popup)
        popup="$(dirname "$0")/popup.py"
        pkill -f "^/usr/bin/python3 $popup $0" || exec /usr/bin/python3 "$popup" "$0" --details
        ;;
esac
