#!/usr/bin/env bash

## Author : Aditya Shakya (adi1090x)
## Github : @adi1090x
#
## Rofi   : Power Menu
#
## Available Styles
#
## style-1   style-2   style-3   style-4   style-5

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
theme_path="${script_dir}/powermenu.rasi"
confirm_theme_path="${script_dir}/powermenu-confirm.rasi"

confirm=true
for arg in "$@"; do
    case "$arg" in
        --confirm)
            confirm=true
            ;;
        --no-confirm)
            confirm=false
            ;;
    esac
done

# CMDs
uptime="$(uptime -p | sed -e 's/up //g')"
host="$(hostname)"

# item <icon> <label>: an icon with a small label below it
item() { printf "%s\n<span size='14336'>%s</span>" "$1" "$2"; }

# Options, icons from Nerd Fonts (Material Design)
shutdown=$(item $'\U000f0425' "Shut down")
reboot=$(item $'\U000f0709' "Restart")
lock=$(item $'\U000f033e' "Lock")
hibernate=$(item $'\U000f0904' "Hibernate")
logout=$(item $'\U000f0343' "Log out")
yes=$(item $'\U000f012c' "Yes")
no=$(item $'\U000f0156' "No")

# Rofi CMD
rofi_cmd() {
	rofi -dmenu -markup-rows -sep '\0' -eh 2 \
		-p "Goodbye ${USER}" \
		-mesg "Uptime: $uptime" \
		-theme "$theme_path"
}

# Confirmation CMD
confirm_cmd() {
	rofi -dmenu -markup-rows -sep '\0' -eh 2 \
		-p 'Confirmation' \
		-mesg 'Are you Sure?' \
		-theme "$confirm_theme_path"
}

# Ask for confirmation
confirm_exit() {
	if [[ "$confirm" == true ]]; then
		printf '%s\0' "$yes" "$no" | confirm_cmd
	else
		printf '%s\n' "$yes"
	fi
}

# Pass variables to rofi dmenu
run_rofi() {
	printf '%s\0' "$lock" "$hibernate" "$logout" "$reboot" "$shutdown" | rofi_cmd
}

# Execute Command
run_cmd() {
	selected="$(confirm_exit)"
	if [[ "$selected" == "$yes" ]]; then
		if [[ $1 == '--shutdown' ]]; then
			systemctl poweroff
		elif [[ $1 == '--reboot' ]]; then
			systemctl reboot
		elif [[ $1 == '--hibernate' ]]; then
			systemctl hibernate
		elif [[ $1 == '--logout' ]]; then
			if [[ -n "$SWAYSOCK" ]]; then
				swaymsg exit
			else
				i3-msg exit
			fi
		fi
	else
		exit 0
	fi
}

# Actions
chosen="$(run_rofi)"
case "$chosen" in
    "$shutdown")
		run_cmd --shutdown
        ;;
    "$reboot")
		run_cmd --reboot
        ;;
	"$lock")
		if [[ -n "$SWAYSOCK" ]]; then
			~/.config/sway/scripts/lock.sh
		elif which betterlockscreen >/dev/null 2>&1; then
			betterlockscreen -l
		elif which i3lock >/dev/null 2>&1; then
			i3lock
		fi
        ;;
	"$hibernate")
		run_cmd --hibernate
        ;;
	"$logout")
		run_cmd --logout
        ;;
esac
