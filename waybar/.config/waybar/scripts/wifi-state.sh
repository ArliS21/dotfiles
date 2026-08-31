#!/usr/bin/env bash
# Estado de red para waybar: conectado (SSID), offline o modo avión.
IFACE=$(ip -o link show type wifi 2>/dev/null | awk '{print $2}' | cut -d: -f1 | head -1)
[ -z "$IFACE" ] && IFACE=wlan0

if rfkill list wifi 2>/dev/null | grep -q "blocked: yes"; then
    printf '{"text":"\342\234\210 Airplane","class":"airplane"}'
    exit 0
fi

ssid=$(timeout 2 iwctl station "$IFACE" show 2>/dev/null | \
    sed -n 's/^[[:space:]]*Connected network[[:space:]][[:space:]]//p' | head -1 | xargs)
if [ -n "$ssid" ]; then
    printf '{"text":"\340\270\253 %s","class":"connected"}' "$ssid"
else
    printf '{"text":"\363\260\244\255 Offline","class":"disconnected"}'
fi
