#!/bin/bash
# Click toggles keeping the Mac (and display) awake
source "$CONFIG_DIR/colors.sh"
PIDFILE="$HOME/.cache/sketchybar_caffeinate.pid"; mkdir -p "$HOME/.cache"
running() { [ -f "$PIDFILE" ] && kill -0 "$(cat "$PIDFILE")" 2>/dev/null; }
if [ "$1" = "toggle" ]; then
  if running; then kill "$(cat "$PIDFILE")"; rm -f "$PIDFILE"
  else nohup caffeinate -di >/dev/null 2>&1 & echo $! > "$PIDFILE"; fi
fi
if running; then sketchybar --set caffeinate icon.color=$YELLOW
else             sketchybar --set caffeinate icon.color=$TEXT_DIM; fi
