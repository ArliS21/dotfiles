#!/usr/bin/env bash
# Menú Wi-Fi (estilo Control Center): lista redes y conecta.
DIR="$(dirname "$(readlink -f "$0")")"
# shellcheck source=popup-common.sh
source "$DIR/popup-common.sh"

IFACE=$(ip -o link show type wifi 2>/dev/null | awk '{print $2}' | cut -d: -f1 | head -1)
[ -z "$IFACE" ] && IFACE=wlan0

timeout 5 iwctl station "$IFACE" scan >/dev/null 2>&1 || true

list=""
for _ in $(seq 1 20); do
    list=$(timeout 4 iwctl station "$IFACE" get-networks 2>/dev/null | sed -r 's/\x1b\[[0-9;]*m//g' | \
        awk '/Network name|^----|Available networks/{next} NF>=3 {
            if ($1==">") {nm=$2; sec=$3; sig=$4} else {nm=$1; sec=$2; sig=$3}
            if (sec=="psk" || sec=="nopass" || sec=="none") printf "%s [%s]\n", nm, (sig!=""?sig:"·") }')
    [ "$(echo "$list" | grep -c .)" -ge 3 ] && break
    sleep 1
done

[ -z "$list" ] && list="Sin redes Wi-Fi"

mapfile -t items < <(echo "$list")

sel=$(wofi_popup "Wi-Fi" 2>/dev/null)
[ -z "$sel" ] && exit 0
idx=$(pick_index "$sel")
[ "$idx" = "-1" ] && exit 0

ssid=$(echo "${items[$idx]}" | sed 's/ *\[.*\]$//' | xargs)
[ -z "$ssid" ] && exit 0

if iwctl station "$IFACE" show 2>/dev/null | grep -qi "Connected network.*$ssid"; then
    notify-send Waybar "Ya estás en $ssid"
    exit 0
fi

# intentar abierta/sin clave primero
if timeout 10 iwctl station "$IFACE" connect "$ssid" >/dev/null 2>&1; then
    notify-send Waybar "Conectado a $ssid"
    exit 0
fi

# requiere clave → pedirla (popup anclado al cursor)
pass=$(printf '' | wofi_input "Clave de \"$ssid\"" 2>/dev/null)
[ -z "$pass" ] && notify-send Waybar "Conexión cancelada" && exit 0

timeout 15 iwctl -P "$pass" station "$IFACE" connect "$ssid" >/dev/null 2>&1 \
    && notify-send Waybar "Conectado a $ssid" \
    || notify-send Waybar "Fallo: contraseña incorrecta"
