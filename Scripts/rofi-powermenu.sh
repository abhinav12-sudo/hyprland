#!/usr/bin/env bash

# CMDs
uptime="$(uptime -p | sed -e 's/up //g;s/ minutes/m/g;s/ hours*,/h/g')"

# Options (Nerd Font glyphs written as escapes so they can't get lost when copying)
hibernate=$'\U000f04b2'   # 󰒲
shutdown=$'\U000f0425'    # 󰐥
reboot=$'\U000f0709'      # 󰜉
lock=$'\U000f033e'        # 󰌾
suspend=$'\U000f0904'     # 󰤄
logout=$'\U000f0343'      # 󰍃
yes=$'\U000f012c'         # 󰄬
no=$'\U000f0156'          # 󰅖

# Rofi CMD
rofi_cmd() {
	rofi -dmenu \
		-p "  $USER" \
		-mesg "  Uptime: $uptime" \
		-config powermenu-config.rasi
}

# Confirmation CMD
confirm_cmd() {
	rofi -theme-str 'window {location: center; anchor: center; fullscreen: false; width: 350px;}' \
		-theme-str 'mainbox {orientation: vertical; children: [ "message", "listview" ];}' \
		-theme-str 'listview {columns: 2; lines: 1;}' \
		-theme-str 'element-text {horizontal-align: 0.5;}' \
		-theme-str 'textbox {horizontal-align: 0.5;}' \
		-dmenu \
		-p 'Confirmation' \
		-mesg 'Are you sure?' \
		-config powermenu-config.rasi
}

# Ask for confirmation
confirm_exit() {
	printf '%s\n%s\n' "$yes" "$no" | confirm_cmd
}

# Pass variables to rofi dmenu
run_rofi() {
	printf '%s\n%s\n%s\n%s\n%s\n%s\n' "$lock" "$reboot" "$logout" "$suspend" "$shutdown" "$hibernate" | rofi_cmd
}

# Execute Command
run_cmd() {
	selected="$(confirm_exit)"
	# Only continue on an explicit "yes" (Escape returns an empty string)
	if [[ -n "$selected" && "$selected" == "$yes" ]]; then
		if [[ $1 == '--shutdown' ]]; then
			systemctl poweroff || loginctl poweroff
		elif [[ $1 == '--reboot' ]]; then
			systemctl reboot || loginctl reboot
		elif [[ $1 == '--hibernate' ]]; then
			systemctl hibernate
		elif [[ $1 == '--suspend' ]]; then
			playerctl pause 2>/dev/null || true
			wpctl set-mute @DEFAULT_AUDIO_SINK@ 1 2>/dev/null || true
			systemctl suspend
		elif [[ $1 == '--logout' ]]; then
			if command -v hyprshutdown >/dev/null 2>&1; then
				hyprshutdown
			else
				hyprctl dispatch 'hl.dsp.exit()' || pkill Hyprland || loginctl terminate-user "$USER"
			fi
		fi
	else
		exit 0
	fi
}

# Actions
chosen="$(run_rofi)"
case "${chosen}" in
	"$shutdown")
		run_cmd --shutdown
		;;
	"$reboot")
		run_cmd --reboot
		;;
	"$hibernate")
		run_cmd --hibernate
		;;
	"$lock")
		pidof hyprlock || hyprlock
		;;
	"$suspend")
		run_cmd --suspend
		;;
	"$logout")
		run_cmd --logout
		;;
esac