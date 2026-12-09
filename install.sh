#!/usr/bin/env bash
# Restore this setup on a Mac: Homebrew packages, Oh My Zsh, dotfiles, services.
# Existing files in ~ are moved to ~/.macsetup-backup/<timestamp>/ first.
set -euo pipefail
cd "$(dirname "$0")"
source ./files.sh

# 1. Homebrew + packages
if ! command -v brew >/dev/null; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi
brew bundle --file=Brewfile
brew bundle --file=Brewfile.apps

# Node (via fnm), same version as before
eval "$(fnm env)"; fnm install 23.11.1; fnm default 23.11.1

# 2. Oh My Zsh (keep our .zshrc)
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

# 3. Dotfiles
backup="$HOME/.macsetup-backup/$(date +%Y%m%d-%H%M%S)"
for f in "${FILES[@]}"; do
  if [[ -e "$HOME/$f" ]]; then
    mkdir -p "$backup/$(dirname "$f")"
    mv "$HOME/$f" "$backup/$f"
  fi
  mkdir -p "$HOME/$(dirname "$f")"
  cp -R "home/$f" "$HOME/$f"
done
echo "Previous files (if any) saved in $backup"

# 4. macOS: auto-hide the menu bar (SketchyBar sits in its place)
defaults write NSGlobalDomain _HIHideMenuBar -bool true
killall SystemUIServer 2>/dev/null || true

# Screenshots go to ~/Screenshots instead of the Desktop
mkdir -p "$HOME/Screenshots"
defaults write com.apple.screencapture location "$HOME/Screenshots"

# 5. Wallpaper
osascript -e "tell application \"System Events\" to tell every desktop to set picture to \"$HOME/Wallpapers/shibuya-solid.png\"" || true

# Firefox theme (Firefox must have been opened once so a profile exists)
prof=$(firefox_profile || true)
if [[ -n "$prof" ]]; then
  for f in "${FIREFOX_FILES[@]}"; do
    mkdir -p "$prof/$(dirname "$f")"; cp "firefox/$f" "$prof/$f"
  done
  echo "Firefox theme installed; restart Firefox."
else
  echo "Firefox theme skipped: open Firefox once, then re-run install.sh."
fi

# 6. Start bar, borders and the window manager
brew services restart sketchybar
brew services restart borders
open -a AeroSpace

echo "Done. Open WezTerm for the new shell."
