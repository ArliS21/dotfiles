#!/usr/bin/env bash
# Alterna modo avión (rfkill wifi).
if rfkill list wifi 2>/dev/null | grep -q "blocked: no"; then
    rfkill block wifi
    notify-send Waybar "Modo avión activado"
else
    rfkill unblock wifi
    notify-send Waybar "Wi-Fi habilitado"
fi
