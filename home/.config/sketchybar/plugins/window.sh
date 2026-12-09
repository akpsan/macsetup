#!/bin/bash
APP=$(aerospace list-windows --focused --format '%{app-name}' 2>/dev/null)
sketchybar --set "$NAME" label="${APP:-Desktop}"
