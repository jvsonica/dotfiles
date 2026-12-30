#!/bin/bash
# Battery details for waybar; the bar itself uses waybar's own battery module.
#   --details  print status, time left, power, charge, health and other devices
#   --popup    toggle a popup with the details

export LC_ALL=C
supplies=/sys/class/power_supply
battery=$supplies/BAT0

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
    local status now full design voltage current device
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

    # Wireless mouse, keyboard, headset...
    local separator=$'\n'
    for device in "$supplies"/*; do
        [[ "$(cat "$device/scope" 2>/dev/null)" == "Device" && -r "$device/capacity" ]] || continue
        printf '%s' "$separator"
        separator=
        row "$(head -c 15 "$device/model_name")" "$(<"$device/capacity")%"
    done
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
