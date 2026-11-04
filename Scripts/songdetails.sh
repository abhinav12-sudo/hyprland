#!/bin/bash

# Prints "title 󰎆  artist" for the current player (used by the hyprlock song label).
# Prints nothing when no player is running.

song_info=$(playerctl metadata --format '{{title}} 󰎆  {{artist}}' 2>/dev/null)

[ -z "$song_info" ] && exit 0

# hyprlock labels use markup, so escape characters that would break it (&, <, >)
song_info=${song_info//&/&amp;}
song_info=${song_info//</&lt;}
song_info=${song_info//>/&gt;}

echo "$song_info"