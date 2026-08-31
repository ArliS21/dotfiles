#!/usr/bin/env bash
# ════════════════════════════════════════════════════════════════
#  themer.sh · aplica un wallpaper y regenera el tema Material You
#  ────────────────────────────────────────────────────────────────
#  Uso:
#    themer.sh                      → siguiente fondo aleatorio
#    themer.sh /ruta/al/fondo.jpg   → fondo concreto
#    themer.sh -r                   → reusa el fondo actual (regenera theme)
#    themer.sh --next / --prev      → ciclo por la carpeta de wallpapers
#  ════════════════════════════════════════════════════════════════
set -euo pipefail

DIR="$(CDPATH= cd -- "$(dirname -- "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
# shellcheck source=themelib.sh
source "$DIR/themelib.sh"

WALLPAPER_DIR="${WALLPAPER_DIR:-$HOME/dotfiles/wallpapers}"

# ── Args ─────────────────────────────────────────────────────────
MODE="random"
TARGET=""

pick_random() {
    local -a files=()
    local f
    shopt -s nullglob nocaseglob
    for f in "$WALLPAPER_DIR"/*.{jpg,jpeg,png,webp,bmp}; do
        files+=("$f")
    done
    shopt -u nullglob nocaseglob
    [[ ${#files[@]} -eq 0 ]] && files+=("$WALLPAPER_DIR/default.jpg")
    echo "${files[RANDOM % ${#files[@]}]}"
}

cycle() {
    local dir="${1:-forward}"
    local -a files=()
    local f
    shopt -s nullglob nocaseglob
    for f in "$WALLPAPER_DIR"/*.{jpg,jpeg,png,webp,bmp}; do files+=("$f"); done
    shopt -u nullglob nocaseglob
    [[ ${#files[@]} -eq 0 ]] && files+=("$WALLPAPER_DIR/default.jpg")

    local cur
    cur="$(current_wallpaper)"
    local idx=0 i
    for i in "${!files[@]}"; do
        [[ "${files[$i]}" == "$cur" ]] && { idx=$i; break; }
    done
    if [[ "$dir" == "backward" ]]; then
        idx=$(( (idx - 1 + ${#files[@]}) % ${#files[@]} ))
    else
        idx=$(( (idx + 1) % ${#files[@]} ))
    fi
    echo "${files[$idx]}"
}

# ── Parse ────────────────────────────────────────────────────────
case "${1:-}" in
    -r|--reuse)  MODE="reuse" ;;
    --next)      MODE="cycle"; DIRECTION="forward" ;;
    --prev|--previous) MODE="cycle"; DIRECTION="backward" ;;
    -h|--help)
        grep '^#' "$0" | sed 's/^# \?//' | head -20
        exit 0
        ;;
    -*) echo "opción desconocida: $1" >&2; exit 1 ;;
    "")  MODE="random" ;;
    *)   MODE="target"; TARGET="$1" ;;
esac

WALL_FILE="$(current_wallpaper)"
case "$MODE" in
    random) WALL_FILE="$(pick_random)" ;;
    cycle)  WALL_FILE="$(cycle "$DIRECTION")" ;;
    reuse)  WALL_FILE="$(current_wallpaper)" ;;
    target) WALL_FILE="$TARGET" ;;
esac

echo "→ Wallpaper: $WALL_FILE"
set_wallpaper "$WALL_FILE"
echo "→ Generando tema Material You…"
generate_theme "$WALL_FILE"
echo "→ Recargando aplicaciones…"
reload_apps
echo "✔ Listo"
