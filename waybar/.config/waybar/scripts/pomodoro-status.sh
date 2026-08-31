#!/usr/bin/env bash
# Estado del pomodoro para waybar (con transiciones automáticas).
S=$HOME/.local/state/waybar/pomodoro.json

if [ ! -s "$S" ]; then
    printf '{"text":"·","class":"idle"}'
    exit 0
fi

read -r phase until < <(python3 -c "import json;d=json.load(open('$S'));print(d['phase'],d.get('until',0))")
now=$(date +%s)
BREAK=300

if [ "$until" -le "$now" ]; then
    if [ "$phase" = work ]; then
        until=$((now+BREAK)); phase=break
        printf '{"phase":"%s","until":%d}\n' "$phase" "$until" > "$S"
        notify-send Waybar "Pomodoro: descanso (5 min)" 2>/dev/null || true
    else
        rm -f "$S"; phase=idle
        notify-send Waybar "Pomodoro: sesión completada" 2>/dev/null || true
    fi
fi

if [ "$phase" = idle ]; then
    printf '{"text":"·","class":"idle"}'
    exit 0
fi

rem=$((until-now)); [ "$rem" -lt 0 ] && rem=0
mm=$((rem/60)); ss=$(printf '%02d' $((rem%60)))

case "$phase" in
    work)  icon="▶"; cls=work ;;
    break) icon="☕"; cls=break ;;
esac
printf '{"text":"%s %d:%s","class":"%s"}' "$icon" "$mm" "$ss" "$cls"
