#!/usr/bin/env bash
# Apply the Shibuya Firefox theme (user.js + chrome/*.css) to the default Firefox profile.
# Works on its own or from ../install.sh. If Firefox has never been opened, it is
# started once in the background (no window) so that it creates its profile.
set -euo pipefail
cd "$(dirname "$0")"

FIREFOX_BIN="/Applications/Firefox.app/Contents/MacOS/firefox"
BASE="$HOME/Library/Application Support/Firefox"
FILES=(user.js chrome/userChrome.css chrome/userContent.css)

profile() {
  local rel
  rel=$(awk -F= '/^\[Install/{i=1} i&&/^Default=/{print $2; exit}' "$BASE/profiles.ini" 2>/dev/null || true)
  [[ -n "$rel" && -d "$BASE/$rel" ]] && echo "$BASE/$rel"
}

if [[ ! -x "$FIREFOX_BIN" ]]; then
  echo "Firefox is not installed (expected $FIREFOX_BIN). Install it first: brew install --cask firefox"
  exit 1
fi

prof=$(profile || true)
if [[ -z "$prof" ]]; then
  echo "No Firefox profile yet: starting Firefox once in the background to create it..."
  "$FIREFOX_BIN" --headless about:blank >/dev/null 2>&1 &
  pid=$!
  for _ in $(seq 1 30); do
    sleep 1
    prof=$(profile || true)
    [[ -n "$prof" && -f "$prof/prefs.js" ]] && break
  done
  kill "$pid" 2>/dev/null || true
  wait "$pid" 2>/dev/null || true
  if [[ -z "$prof" ]]; then
    echo "Could not create a Firefox profile. Open Firefox once, quit it, and run this script again."
    exit 1
  fi
fi

echo "Firefox profile: $prof"
stamp=$(date +%Y%m%d-%H%M%S)
for f in "${FILES[@]}"; do
  mkdir -p "$prof/$(dirname "$f")"
  if [[ -f "$prof/$f" ]] && ! cmp -s "$f" "$prof/$f"; then
    cp "$prof/$f" "$prof/$f.bak-$stamp"   # keep the previous version
  fi
  cp "$f" "$prof/$f"
  echo "  installed $f"
done

if pgrep -xq firefox; then
  echo "Done. Firefox is running: quit it (Cmd+Q) and reopen to see the theme."
else
  echo "Done. Open Firefox to see the theme."
fi
