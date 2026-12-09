#!/bin/bash
# 8-slice pie (mirrored: fills counter-clockwise), drawn from icons/pie_N.png;
# lightning bolt while charging; red pie at 15% or below.
source "$CONFIG_DIR/colors.sh"
B=$(pmset -g batt)
PCT=$(echo "$B" | grep -Eo '[0-9]+%' | head -1 | tr -d '%')
[ -z "$PCT" ] && exit 0
if echo "$B" | grep -q 'AC Power'; then
  sketchybar --set "$NAME" icon= icon.color=$YELLOW icon.width=dynamic \
             icon.background.drawing=off
else
  N=$(( PCT * 8 / 100 )); SUFFIX=""; [ "$PCT" -le 15 ] && SUFFIX="_red"
  sketchybar --set "$NAME" icon="" icon.width=39 icon.background.drawing=on \
             icon.background.image="$CONFIG_DIR/icons/pie_${N}${SUFFIX}.png" icon.background.image.drawing=on
fi
