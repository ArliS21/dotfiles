#!/usr/bin/env bash
# Menú Bluetooth (estilo Control Center): encender/apagar, escanear, conectar, olvidar.
DIR="$(dirname "$(readlink -f "$0")")"
# shellcheck source=popup-common.sh
source "$DIR/popup-common.sh"

items=()
act=()

if bluetoothctl show 2>/dev/null | grep -q "Powered: yes"; then
    items+=("󰂰  Apagar Bluetooth");                 act+=("power:off")
    items+=("󰥧  Escanear dispositivos");             act+=("scan")
else
    items+=("󰂲  Encender Bluetooth");               act+=("power:on")
fi

declare -a DEVS
mapfile -t DEVS < <(bluetoothctl devices 2>/dev/null | sed -r 's/^\s*Device ([0-9A-F:]{17}) (.*)$/\1\t\2/')
unset forgot
for d in "${DEVS[@]}"; do
    [ -n "$d" ] || continue
    mac=${d%%$'\t'*}; name=${d#*$'\t'}
    state=$(bluetoothctl info "$mac" 2>/dev/null | grep -m1 "Connected:" | awk '{print $2}')
    if [ "$state" = "yes" ]; then
        items+=("󱖟  $name  ($mac)");                act+=("disconnect:$mac")
    else
        items+=("󱗼  $name  ($mac)");                act+=("connect:$mac")
    fi
done

# ── Sección: olvidar dispositivos ──
items+=("─── Olvidar dispositivo ───"); act+=("")
for d in "${DEVS[@]}"; do
    [ -n "$d" ] || continue
    mac=${d%%$'\t'*}; name=${d#*$'\t'}
    items+=("󰩈  $name  ($mac)");                     act+=("forget:$mac")
done

sel=$(wofi_popup "Bluetooth" 2>/dev/null)
[ -z "$sel" ] && exit 0
idx=$(pick_index "$sel")
[ "$idx" = "-1" ] && exit 0

a=${act[$idx]}
case "$a" in
    "power:on")  bluetoothctl power on  >/dev/null 2>&1 && notify-send Waybar "Bluetooth encendido" ;;
    "power:off") bluetoothctl power off >/dev/null 2>&1 && notify-send Waybar "Bluetooth apagado" ;;
    "scan")      notify-send Waybar "Escaneando dispositivos..."; bluetoothctl --timeout 8 scan on >/dev/null 2>&1 ;;
    connect:*)   mac="${a#connect:}"; bluetoothctl connect "$mac" >/dev/null 2>&1 \
                     && notify-send Waybar "Conectado a $mac" || notify-send Waybar "Fallo al conectar" ;;
    disconnect:*) mac="${a#disconnect:}"; bluetoothctl disconnect "$mac" >/dev/null 2>&1 \
                     && notify-send Waybar "Desconectado" ;;
    forget:*)    mac="${a#forget:}"; bluetoothctl remove "$mac" >/dev/null 2>&1 \
                     && notify-send Waybar "Dispositivo olvidado" || notify-send Waybar "No se pudo olvidar" ;;
esac
