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

# Firefox theme: copied to/from the default Firefox profile (its folder name differs per Mac)
FIREFOX_FILES=(user.js chrome/userChrome.css chrome/userContent.css)
firefox_profile() {
  local base="$HOME/Library/Application Support/Firefox"
  local rel
  rel=$(awk -F= '/^\[Install/{i=1} i&&/^Default=/{print $2; exit}' "$base/profiles.ini" 2>/dev/null)
  [[ -n "$rel" && -d "$base/$rel" ]] && echo "$base/$rel"
}
