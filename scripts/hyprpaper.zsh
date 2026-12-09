#! /usr/bin/env zsh

# Do nothing unless hyprpaper is there:
if ! command -v hyprpaper &> /dev/null; then
  print "Executable missing: hyprpaper"
  exit 1
fi

# Wallpapers folder:
local WALLPAPER_DIR="${HOME}/.config/wallpaper.d"

# Hyprpaper per-monitor config folder:
local HYPRPAPER_MONITORS="${HOME}/.cache/hyprpaper/monitors.conf"

# Ensure the folder exists:
mkdir -p "${HYPRPAPER_MONITORS:h}"

# Always generate a blank config file:
print "" >| "${HYPRPAPER_MONITORS}"

# Then add in an entry for each file in there:
for wallpaper in "${WALLPAPER_DIR}"/*(N-.); do
  print "
wallpaper {
  monitor = ${wallpaper:t}
  path = ${wallpaper}
  fit_mode = cover
}
" >> "${HYPRPAPER_MONITORS}"
done

# Now, kill all instances of hyprpaper:
killall hyprpaper &> /dev/null

# And start a new one:
hyprpaper

