#!/usr/bin/env bash
# Menú de energía (estilo Control Center).
DIR="$(dirname "$(readlink -f "$0")")"
# shellcheck source=popup-common.sh
source "$DIR/popup-common.sh"

items=("󰤆  Bloquear pantalla"
       "󰒲  Suspender"
       "󰁿  Cerrar sesión"
       "󰒄  Reiniciar"
       "󰁸  Apagar")
act=("lock" "suspend" "logout" "reboot" "poweroff")

sel=$(wofi_popup "Energía" 2>/dev/null)
[ -z "$sel" ] && exit 0
idx=$(pick_index "$sel")
[ "$idx" = "-1" ] && exit 0

case "${act[$idx]}" in
    lock)      loginctl lock-session ;;
    suspend)   loginctl suspend ;;
    logout)    loginctl terminate-session "${XDG_SESSION_ID}" ;;
    reboot)    systemctl reboot ;;
    poweroff)  systemctl poweroff ;;
esac
