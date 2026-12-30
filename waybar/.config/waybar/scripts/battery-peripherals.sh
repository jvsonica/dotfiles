#!/bin/bash
# Prints "<name><tab><percent>" for each connected wireless device (mouse,
# keyboard...) whose battery the kernel reports, whatever the brand. Prints
# nothing without one.

for device in /sys/class/power_supply/*; do
    [[ "$(cat "$device/scope" 2>/dev/null)" == "Device" ]] || continue
    # Some receivers keep the entry around while the device is away
    [[ "$(cat "$device/online" 2>/dev/null)" == "0" ]] && continue
    name=$(cat "$device/model_name" 2>/dev/null)
    capacity=$(cat "$device/capacity" 2>/dev/null)
    [[ -n "$capacity" ]] && printf '%s\t%s\n' "${name:-Wireless device}" "$capacity%"
done
exit 0
