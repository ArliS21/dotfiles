#!/usr/bin/env bash
# Pomodoro: start | stop | toggle
STATE_DIR=$HOME/.local/state/waybar
mkdir -p "$STATE_DIR"
S="$STATE_DIR/pomodoro.json"

WORK=1500   # 25 min
BREAK=300   # 5 min
now=$(date +%s)

start() { printf '{"phase":"work","remaining":%d,"until":%d}\n' "$WORK" $((now+WORK)) > "$S"; notify-send Waybar "Pomodoro: trabajo (25 min)"; }
stop()  { rm -f "$S"; notify-send Waybar "Pomodoro: detenido"; }

case "${1:-toggle}" in
    start)  start ;;
    stop)   stop ;;
    toggle|*) if [ -s "$S" ]; then stop; else start; fi ;;
esac
