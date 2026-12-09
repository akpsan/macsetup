#!/usr/bin/env bash
# Copy the live dotfiles from ~ into this repo (run before committing).
set -euo pipefail
cd "$(dirname "$0")"
source ./files.sh

for f in "${FILES[@]}"; do
  if [[ -e "$HOME/$f" ]]; then
    mkdir -p "home/$(dirname "$f")"
    rsync -a --delete "$HOME/$f" "home/$(dirname "$f")/"
  else
    echo "skip (missing): ~/$f"
  fi
done
prof=$(firefox_profile || true)
if [[ -n "$prof" ]]; then
  for f in "${FIREFOX_FILES[@]}"; do
    [[ -f "$prof/$f" ]] && mkdir -p "firefox/$(dirname "$f")" && cp "$prof/$f" "firefox/$f"
  done
else
  echo "skip: no Firefox profile found"
fi
brew bundle dump --file=Brewfile --force
git status --short
