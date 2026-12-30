#!/bin/bash
# Prints "<model><tab><percent>" for a headset behind a Jabra USB dongle, which
# the kernel and UPower can't see. Prints nothing without a dongle or when the
# headset is off.
#
# Jabra only. Tested with a Link 390 dongle and an Evolve2 65; other models
# should speak the same protocol.
#
# Asks the headset over the dongle's vendor HID report (Jabra's GNP protocol):
#   request: 05 04 00 <seq> 46 <command, 2 bytes>, padded to 64 bytes
#   reply:   05 00 04 <seq> <type and length> <command> <payload>
#   refusal: same, with fe as the first command byte

# query <command as 4 hex digits>: print the reply's payload in hex
query() {
    local seq reply
    printf -v seq '%02x' $((RANDOM % 256))
    { printf "\\x05\\x04\\x00\\x$seq\\x46\\x${1:0:2}\\x${1:2:2}"; head -c 57 /dev/zero; } |
        dd bs=64 iflag=fullblock status=none >&"$hid" 2>/dev/null
    # Other reports (buttons, volume...) may arrive before the reply
    for _ in {1..5}; do
        reply=$(timeout 0.3 dd bs=64 count=1 status=none <&"$hid" 2>/dev/null | od -An -v -tx1 | tr -d ' \n')
        case "$reply" in
            "" | 050004"$seq"??fe*) return 1 ;;
            050004"$seq"??"$1"*) echo "${reply:14}"; return ;;
        esac
    done
    return 1
}

for uevent in /sys/class/hidraw/*/device/uevent; do
    grep -qs '^HID_ID=0003:00000B0E:' "$uevent" || continue
    node=${uevent#/sys/class/hidraw/}
    node=/dev/${node%%/*}
    [[ -r "$node" && -w "$node" ]] || continue
    { exec {hid}<>"$node"; } 2>/dev/null || continue

    # Battery payload: <flags, bit 0 = charging> <percent>
    if battery=$(query 1202); then
        charging=
        ((16#${battery:0:2} & 1)) && charging=" +"

        # Name payload: <length> <text>
        name=
        if text=$(query 0200); then
            text=${text:2:$((16#${text:0:2} * 2))}
            name=$(printf '%b' "$(sed 's/../\\x&/g' <<<"$text")" | tr -d '[:cntrl:]')
        fi
        printf '%s\t%s\n' "${name:-Jabra headset}" "$((16#${battery:2:2}))%$charging"
    fi
    exec {hid}>&-
done
exit 0
