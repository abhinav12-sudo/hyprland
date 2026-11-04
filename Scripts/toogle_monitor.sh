#!/usr/bin/env bash
# author: @narsell

# Script to toggle on or off a given monitor

if [[ -z "$1" ]]; then
	echo "ERROR: Expected monitor name! Get it from 'hyprctl monitors all'"
	exit 1
fi

# Settings used when the monitor gets re-enabled.
declare -A MONITOR_POS=(
	["eDP-1"]="auto"
	["HDMI-A-1"]="0x0"
	["DP-1"]="2560x0"
)
declare -A MONITOR_RES=(
	["eDP-1"]="preferred"
	["HDMI-A-1"]="2560x1440@120"
	["DP-1"]="preferred"
)

MONITOR_NAME=$1

# Apply a monitor setting. Uses the legacy `hyprctl keyword monitor` command.
# (If your Hyprland version rejects it with the Lua config, see the note at the bottom.)
apply_monitor() {
	local out
	out=$(hyprctl keyword monitor "$1" 2>&1)
	if [[ $? -ne 0 || "$out" == *[Ee]rror* ]]; then
		echo "Hyprland rejected the command: $out"
		notify-send -u normal "Monitor toggle failed" "$out"
		return 1
	fi
	return 0
}

# Names of the monitors that are currently active
ACTIVE=$(hyprctl -j monitors | jq -r '.[].name')

if grep -qxF "$MONITOR_NAME" <<<"$ACTIVE"; then
	# Never turn off the last remaining screen
	if [[ $(grep -c . <<<"$ACTIVE") -le 1 ]]; then
		echo "Refusing to disable $MONITOR_NAME: it is the only active monitor."
		notify-send -u low "Monitor toggle" "Can't disable the only active monitor"
		exit 1
	fi
	echo "Trying to disable $MONITOR_NAME"
	apply_monitor "$MONITOR_NAME, disable"
else
	if [[ -z "${MONITOR_RES[$MONITOR_NAME]}" || -z "${MONITOR_POS[$MONITOR_NAME]}" ]]; then
		echo "ERROR: Missing settings for $MONITOR_NAME!"
		exit 1
	fi
	ENABLE_SETTINGS="$MONITOR_NAME, ${MONITOR_RES[$MONITOR_NAME]}, ${MONITOR_POS[$MONITOR_NAME]}, 1.00"
	echo "Trying to enable $MONITOR_NAME: $ENABLE_SETTINGS"
	apply_monitor "$ENABLE_SETTINGS"
fi

# NOTE: if `hyprctl keyword monitor` stops working on your Lua-based Hyprland,
# check the wiki for the Lua equivalent of changing a monitor at runtime
# (hl.monitor({ output = ..., mode = ..., position = ..., scale = ... }))
# and replace the hyprctl call inside apply_monitor() with it.