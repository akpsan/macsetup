#!/bin/bash
# Show only workspaces that have windows, plus the focused one (filled tile)
source "$CONFIG_DIR/colors.sh"
FOCUSED="${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused)}"
OCCUPIED=" $(aerospace list-workspaces --monitor all --empty no | tr '\n' ' ') "
args=()
for sid in 1 2 3 4 5 6 7 8 9; do
  if [ "$sid" = "$FOCUSED" ]; then
    args+=(--set space.$sid drawing=on background.color=$TILE_ACTIVE_BG label.color=$TILE_ACTIVE_FG)
  elif [[ "$OCCUPIED" == *" $sid "* ]]; then
    args+=(--set space.$sid drawing=on background.color=0x00000000 label.color=$TEXT)
  else
    args+=(--set space.$sid drawing=off)
  fi
done
sketchybar "${args[@]}"
