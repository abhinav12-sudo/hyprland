#!/usr/bin/env bash
# author: @narsell

# A script that runs pywal to generate colors from a wallpaper and reloads applications.
# If a wallpaper path is not provided, it will reload the current theme from the currently selected wallpaper.

set -e

WAL_CACHE_DIR="${HOME}/.cache/wal"
COLORGEN_BACKEND="colorthief"
WAL_CMD="wal --cols16=lighten --backend=${COLORGEN_BACKEND}"

if [[ -z "$1" ]]; then
    echo "No wallpaper path provided, updating colors with current wallpaper..."
    $WAL_CMD -w
else
    WALLPAPER_PATH="$1"
    echo "Setting new theme from: ${WALLPAPER_PATH}..."
    $WAL_CMD -i "$WALLPAPER_PATH"
fi

# Vesktop theme (now runs for both a new wallpaper and a plain reload)
if [[ -f "${WAL_CACHE_DIR}/last_used_theme" ]]; then
    LAST_USED_THEME=$(cat "${WAL_CACHE_DIR}/last_used_theme")
    if [[ -n "$LAST_USED_THEME" ]]; then
        echo "Updating Vesktop walcord with theme ${LAST_USED_THEME}..."
        walcord -j "${WAL_CACHE_DIR}/schemes/${LAST_USED_THEME}" \
            -t ~/.config/vesktop/themes/midnight-vesktop.template.css \
            -o ~/.config/vesktop/themes/midnight-vesktop.theme.css || true
    fi
fi

echo "Reloading swaync notification control center..."
swaync-client -rs || true

echo "Updating Firefox theme..."
pywalfox update --verbose -p || true

echo "Merging Xresources for dmenu and other X apps..."
xrdb -merge ~/.Xresources || true

echo "Reloading kitty colors..."
pkill -USR1 kitty || true

echo "Reloading Hyprland (borders, shadows)..."
hyprctl reload || true

## NO LONGER NEEDED BECAUSE PYWAL16 HANDLES THIS! ##
    #echo "Reset GTK theme"
    #~/scripts/reset_gtk_theme.sh
    #echo "Reloading Waybar for new theme..."
    #killall -SIGUSR2 waybar

echo "==> Theme update complete!"