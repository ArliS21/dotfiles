#!/usr/bin/env bash
# Reproducción actual (playerctl/mpris) para waybar.
title=$(playerctl metadata --format '{{title}}' 2>/dev/null) || title=""
status=$(playerctl status 2>/dev/null) || true

case "$status" in
    Playing) icon=$'\uF0018'; cls=playing ;;   # nota de música (FA5)
    Paused)  icon=$'\uF04C';  cls=paused ;;     # pausa (FA5)
    *)       exit 0 ;;
esac

if [ "${#title}" -gt 24 ]; then title="${title:0:23}…"; fi
text="$icon $title"
printf '{"text":"%s","class":"%s"}' "$text" "$cls"
