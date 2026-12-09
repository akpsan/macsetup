#!/bin/bash
# Weather (Celsius) for your real location via Location Services (CoreLocationCLI).
# Data: Open-Meteo (elevation-aware, free, no key). Location rounded to ~1 km,
# cached for an hour. If location is unavailable, falls back to wttr.in's IP guess.
CACHE="$HOME/.cache/sketchybar_location"; mkdir -p "$HOME/.cache"
if [ ! -s "$CACHE" ] || [ -n "$(find "$CACHE" -mmin +60 2>/dev/null)" ]; then
  TMP=$(mktemp)
  /opt/homebrew/bin/CoreLocationCLI --format '%latitude,%longitude' > "$TMP" 2>/dev/null &
  PID=$!
  for _ in $(seq 1 15); do kill -0 $PID 2>/dev/null || break; sleep 1; done
  kill $PID 2>/dev/null
  LOC=$(awk -F, 'NF==2 && $1+0==$1 && $2+0==$2 {printf "%.2f,%.2f", $1, $2}' "$TMP")
  rm -f "$TMP"
  [ -n "$LOC" ] && echo "$LOC" > "$CACHE"
fi
LOC=$(cat "$CACHE" 2>/dev/null)

icon_for() {  # $1 = WMO weather code, $2 = is_day (1/0)
  case "$1" in
    0|1)              [ "$2" = 1 ] && echo 󰖙 || echo 󰖔 ;;
    2)                [ "$2" = 1 ] && echo 󰖕 || echo 󰼱 ;;
    3)                echo 󰖐 ;;
    45|48)            echo 󰖑 ;;
    71|73|75|77|85|86) echo 󰖘 ;;
    95|96|99)         echo 󰖓 ;;
    *)                echo 󰖗 ;;
  esac
}

if [ -n "$LOC" ]; then
  J=$(curl -s -m 10 "https://api.open-meteo.com/v1/forecast?latitude=${LOC%,*}&longitude=${LOC#*,}&current=temperature_2m,weather_code,is_day")
  read -r TEMP CODE DAY <<< "$(echo "$J" | /usr/bin/python3 -c 'import json,sys
try:
    c=json.load(sys.stdin)["current"]; print(round(c["temperature_2m"]), c["weather_code"], c["is_day"])
except Exception: pass' 2>/dev/null)"
  if [ -n "$TEMP" ]; then
    sketchybar --set "$NAME" icon="$(icon_for "$CODE" "$DAY")" label="${TEMP}°C"
    exit 0
  fi
fi

# Fallback: wttr.in, location guessed from IP address
DATA=$(curl -s -m 10 "https://wttr.in/?format=%t&m")
[ -n "$DATA" ] && [[ "$DATA" != *Unknown* ]] && sketchybar --set "$NAME" icon=󰖐 label="${DATA#+}"
