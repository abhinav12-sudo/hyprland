#!/bin/bash
#  ██╗    ██╗ █████╗ ██╗     ██╗     ██████╗  █████╗ ██████╗ ███████╗██████╗
#  ██║    ██║██╔══██╗██║     ██║     ██╔══██╗██╔══██╗██╔══██╗██╔════╝██╔══██╗
#  ██║ █╗ ██║███████║██║     ██║     ██████╔╝███████║██████╔╝█████╗  ██████╔╝
#  ██║███╗██║██╔══██║██║     ██║     ██╔═══╝ ██╔══██║██╔═══╝ ██╔══╝  ██╔══██╗
#  ╚███╔███╔╝██║  ██║███████╗███████╗██║     ██║  ██║██║     ███████╗██║  ██║
#   ╚══╝╚══╝ ╚═╝  ╚═╝╚══════╝╚══════╝╚═╝     ╚═╝  ╚═╝╚═╝     ╚══════╝╚═╝  ╚═╝
#
#  ██╗      █████╗ ██╗   ██╗███╗   ██╗ ██████╗██╗  ██╗███████╗██████╗
#  ██║     ██╔══██╗██║   ██║████╗  ██║██╔════╝██║  ██║██╔════╝██╔══██╗
#  ██║     ███████║██║   ██║██╔██╗ ██║██║     ███████║█████╗  ██████╔╝
#  ██║     ██╔══██║██║   ██║██║╚██╗██║██║     ██╔══██║██╔══╝  ██╔══██╗
#  ███████╗██║  ██║╚██████╔╝██║ ╚████║╚██████╗██║  ██║███████╗██║  ██║
#  ╚══════╝╚═╝  ╚═╝ ╚═════╝ ╚═╝  ╚═══╝ ╚═════╝╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝
#
#	Heavily inspired by:  develcooking - https://github.com/develcooking/hyprland-dotfiles
# Info    - This script runs the rofi launcher, to select
#             the wallpapers included in the theme you are in.

# Set some variables
wall_dir="${HOME}/Pictures/Wallpapers"
cache_dir="${HOME}/.cache/thumbnails/wal_selector"
rofi_config_path="${HOME}/.config/rofi/wallpaper-sel-config.rasi"
wallpaper_backend="awww"

# Create cache dir if not exists
mkdir -p "${cache_dir}"

# Convert images in directory and save to cache dir (case-insensitive extensions)
shopt -s nullglob nocaseglob
for imagen in "$wall_dir"/*.{jpg,jpeg,png,webp}; do
	filename=$(basename "$imagen")
	if [ ! -f "${cache_dir}/${filename}" ] ; then
		magick "$imagen" -strip -thumbnail 500x500^ -gravity center -extent 500x500 "${cache_dir}/${filename}"
	fi
done
shopt -u nullglob nocaseglob

# Select a picture with rofi (newest first, images only)
wall_selection=$(
	ls -t -- "${wall_dir}" | grep -iE '\.(jpg|jpeg|png|webp)$' | while IFS= read -r A ; do
		printf '%s\0icon\x1f%s\n' "$A" "${cache_dir}/${A}"
	done | rofi -dmenu -config "${rofi_config_path}"
)

# Set the wallpaper with waypaper
[[ -n "$wall_selection" ]] || exit 1
waypaper --backend "${wallpaper_backend}" --wallpaper "${wall_dir}/${wall_selection}"

exit 0