#!/usr/bin/env bash
# Librería común de popups estilo Control Center (macOS Sequoia) con wofi.
# Posición: se ancla a top_left y se desplaza bajo el icono clicado (cursor).

BOX=400

# Calcula LX / LY: esquina superior-izquierda del popup dentro del monitor enfocado.
popup_geo() {
    local sw sx sy cx cy
    read -r sw sx sy < <(hyprctl monitors -j 2>/dev/null | python3 -c '
import json,sys
try:
    m=json.load(sys.stdin)
    f=[x for x in m if x.get("focused")] or m
    mo=f[0] if f else {"x":0,"y":0,"width":1920,"height":1080}
    print(mo.get("width",1920), mo.get("x",0), mo.get("y",0))
except Exception:
    print("1920 0 0")
')
    read -r cx cy < <(hyprctl cursorpos 2>/dev/null | tr ',' ' ')
    cx=${cx:-0}; cy=${cy:-25}
    lx=$((cx - sx)); ly=$((cy - sy))
    [[ "$lx" -gt $((sw - BOX)) ]] && lx=$((sw - BOX))
    [[ "$lx" -lt 0 ]] && lx=0
    LX=$lx
    LY=$((ly + 14))
}

# Popup de lista: muestra ${items[@]}, devuelve la opción elegida (texto).
# Uso: wofi_popup "PROMPT" [wofi args...]
wofi_popup() {
    local prompt="$1"
    shift
    popup_geo
    local n=${#items[@]}
    [[ "$n" -gt 12 ]] && n=12
    printf '%s\n' "${items[@]}" | wofi --dmenu -i \
        --location 1 --xoffset "$LX" --yoffset "$LY" \
        --width 380 --lines "$n" \
        --prompt "$prompt" "$@"
}

# Entrada libre (nombre, contraseña) anclada bajo el cursor.
wofi_input() {
    local prompt="$1"
    shift
    popup_geo
    wofi --dmenu --location 1 --xoffset "$LX" --yoffset "$LY" \
        --width 380 --lines 1 \
        --prompt "$prompt" "$@"
}

# Ayuda: devuelve el índice de la selección dentro de items (por texto).
pick_index() {
    local sel="$1"
    local i
    for i in "${!items[@]}"; do
        [ "${items[$i]}" = "$sel" ] && { echo "$i"; return 0; }
    done
    echo "-1"
}
