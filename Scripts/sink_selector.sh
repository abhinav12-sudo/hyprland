#!/bin/sh

# Create a list of sinks with pretty names
options=$(pactl -f json list sinks | jq -r '.[] | .description')

# Let the user select a description
selection=$(printf '%s\n' "$options" | rofi -dmenu -config simple-config.rasi \
	-theme-str 'window { width: 700px; height: 285px; }' \
	-theme-str 'entry  { placeholder: "Sink Selector"; }'
)

# Nothing selected (Escape pressed)
[ -z "$selection" ] && exit 0

# Extract the corresponding sink name
sink_name=$(pactl -f json list sinks | jq -r --arg sink_pretty_name "$selection" '.[] | select(.description == $sink_pretty_name) | .name' | head -n1)

notif_title="Sink Switch"

# Set the selected sink as default
if [ -n "$sink_name" ]; then
    pactl set-default-sink "$sink_name" || exit 1

    # Also move audio that is already playing to the new sink
    pactl list short sink-inputs | cut -f1 | while read -r input; do
        pactl move-sink-input "$input" "$sink_name" 2>/dev/null
    done

    notify-send -u low -a "$notif_title" "$notif_title" "$selection"
fi