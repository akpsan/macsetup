# Paths (relative to ~) that backup.sh copies in and install.sh copies out.
# Setup only: no git/gh config, keys or other personal files.
FILES=(
  # Shell
  .zshrc
  .zprofile
  .p10k.zsh
  .hushlogin
  # Desktop: tiling WM, bar, borders, terminal
  .aerospace.toml
  .config/sketchybar
  .config/borders
  .wezterm.lua
  .wezterm.lua.aurora
  Wallpapers/shibuya-solid.png
  # Editors
  "Library/Application Support/Code/User/settings.json"
)
