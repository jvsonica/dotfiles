#!/bin/bash
# CPU usage for waybar: without arguments, prints the percentage once.
# Time waiting for I/O counts as idle; waybar's own module counts it as usage,
# which reads too high with apps that keep io_uring requests open.
#   --details  keep printing usage, load, temperature, clock and the busiest processes
#   --popup    toggle a popup with the details

export LC_ALL=C
last_usage="${XDG_RUNTIME_DIR:-/tmp}/waybar-cpu-usage"
last_sample="${XDG_RUNTIME_DIR:-/tmp}/waybar-cpu-sample"

row() { printf '%-15s %9s\n' "$1" "$2"; }

temperature() {
    local dir
    for dir in /sys/class/hwmon/hwmon*; do
        case "$(<"$dir/name")" in
            coretemp | k10temp) echo "$(($(<"$dir/temp1_input") / 1000)) C"; return ;;
        esac
    done
}

# details <usage> <process list>
details() {
    local temp
    temp=$(temperature)
    row "Usage" "$1"
    row "Load (1 min)" "$(cut -d' ' -f1 /proc/loadavg) / $cores"
    [[ -n "$temp" ]] && row "Temperature" "$temp"
    row "Clock (avg)" "$(awk '{ s += $1 } END { printf "%.1f GHz", s / NR / 1e6 }' /sys/devices/system/cpu/cpu*/cpufreq/scaling_cur_freq)"
    printf '\n%s\n\f' "$2"
}

case "$1" in
    --details)
        cores=$(nproc)
        # Processes have to be measured over time, so show the rest right away
        details "$(cat "$last_usage" 2>/dev/null || echo ...)" $'...\n\n\n\n '

        delay=0.4
        while true; do
            # The first sample of top is an average since boot, so use the second
            sample=$(top -bn2 -d "$delay" -w 200 | awk '/^top -/ { n++ } n == 2')
            usage=$(awk -F'[, ]+' '/^%Cpu/ { for (i = 1; i <= NF; i++) if ($i == "id" || $i == "wa") idle += $(i - 1); printf "%.0f%%", 100 - idle }' <<<"$sample")
            # Share of the whole CPU, so it adds up to the usage above
            processes=$(awk -v cores="$cores" '
                $1 == "PID" { list = 1; next }
                list && $12 != "top" && shown < 5 {
                    printf "%-15s %8.1f%%\n", substr($12, 1, 15), $9 / cores
                    shown++
                }' <<<"$sample")
            details "$usage" "$processes" || exit # the popup was closed
            delay=2
        done
        ;;
    --popup)
        popup="$(dirname "$0")/popup.py"
        pkill -f "^/usr/bin/python3 $popup $0" || exec /usr/bin/python3 "$popup" "$0" --details
        ;;
    *)
        # Usage is measured since the previous run, which is kept in a file
        read -r _ user nice system idle iowait irq softirq steal _ </proc/stat
        busy=$((user + nice + system + irq + softirq + steal))
        total=$((busy + idle + iowait))
        read -r last_busy last_total 2>/dev/null <"$last_sample"
        elapsed=$((total - ${last_total:-0}))
        usage=$((elapsed > 0 ? 100 * (busy - ${last_busy:-0}) / elapsed : 0))
        echo "$busy $total" >"$last_sample"
        echo "$usage%" >"$last_usage"
        printf '%3d\n' "$usage"
        ;;
esac
