#!/usr/bin/env bash
# Sets up the links from pywal's generated templates to their appropriate directories.
# Safe to run multiple times: existing links are replaced, missing folders are created.

WAL="${HOME}/.cache/wal"

# link <source file in the wal cache> <destination path>
link() {
	local src="$1" dest="$2"
	if [[ ! -e "$src" ]]; then
		echo "Skipping (not generated yet): $src"
		return
	fi
	mkdir -p "$(dirname "$dest")"
	ln -sfn "$src" "$dest" && echo "Linked: $dest"
}

# Rofi
link "$WAL/rofi-colors.rasi"           "$HOME/.config/rofi/colors.rasi"
link "$WAL/rofi-simple-config.rasi"    "$HOME/.config/rofi/simple-config.rasi"
link "$WAL/rofi-powermenu-config.rasi" "$HOME/.config/rofi/powermenu-config.rasi"
link "$WAL/rofi-launcher-config.rasi"  "$HOME/.config/rofi/launcher-config.rasi"
link "$WAL/rofi-wallpaper-sel.rasi"    "$HOME/.config/rofi/wallpaper-sel-config.rasi"

# Obsidian theme
link "$WAL/obsidian_template.css" "$HOME/Documents/Obsidian/Meditations/.obsidian/themes/Pywal/theme.css"

# Calibre theme
link "$WAL/pywal.calibre-palette" "$HOME/.config/calibre/palettes/pywal.calibre-palette"

# Heroic launcher theme
link "$WAL/heroic-launcher.css" "$HOME/.config/heroic/themes/heroic-launcher.css"

# Stremio theme
link "$WAL/liquid-glass.theme.css" "$HOME/.config/stremio-enhanced/themes/liquid-glass.theme.css"

# Sioyek theme
link "$WAL/prefs_user.config" "$HOME/.config/sioyek/prefs_user.config"