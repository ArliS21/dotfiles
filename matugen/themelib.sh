#!/usr/bin/env bash
# ════════════════════════════════════════════════════════════════
#  themelib.sh · utilidades compartidas del tema Material You
#  ────────────────────────────────────────────────────────────────
#  Proporciona:
#   • current_wallpaper      → ruta del fondo activo
#   • set_wallpaper <file>   → aplica un fondo y lo recuerda
#   • generate_theme <file>  → matugen image → tokens para todas las apps
#   • has_matugen            → true si matugen+jq están instalados
#  ════════════════════════════════════════════════════════════════

set -euo pipefail

THEME_STATE="${XDG_STATE_HOME:-$HOME/.local/state}/theme"
CURRENT_WALLPAPER_FILE="$THEME_STATE/current-wallpaper"
mkdir -p "$THEME_STATE"

has_matugen() {
    command -v matugen >/dev/null 2>&1 && command -v jq >/dev/null 2>&1
}

current_wallpaper() {
    if [[ -f "$CURRENT_WALLPAPER_FILE" ]]; then
        cat "$CURRENT_WALLPAPER_FILE"
    else
        echo "${HOME}/dotfiles/wallpapers/default.jpg"
    fi
}

# Aplica un wallpaper con hyprpaper (y guarda la ruta).
set_wallpaper() {
    local file="$1"
    [[ -z "$file" ]] && file="$(current_wallpaper)"
    [[ ! -f "$file" ]] && { echo "wallpaper no existe: $file" >&2; return 1; }

    # reinicia hyprpaper con la config del fondo (desacoplado del shell)
    pkill -x hyprpaper 2>/dev/null || true
    sleep 0.3
    if command -v hyprpaper >/dev/null 2>&1; then
        setsid hyprpaper >/dev/null 2>&1 < /dev/null &
        disown 2>/dev/null || true
        sleep 0.6
    fi
    hyprctl hyprpaper wallpaper ",${file}" >/dev/null 2>&1 || true

    echo "$file" > "$CURRENT_WALLPAPER_FILE"
    echo "$file"
}

# Genera la paleta Material You a partir de un wallpaper.
generate_theme() {
    local file="$1"
    [[ -z "$file" ]] && file="$(current_wallpaper)"
    [[ ! -f "$file" ]] && { echo "wallpaper no existe: $file" >&2; return 1; }

    if has_matugen; then
        matugen image --prefer saturation "$file" 2>&1 | sed 's/^/  [matugen] /' || {
            echo "  [themelib] matugen falló; usando paleta por defecto" >&2
            apply_default_colors
        }
    else
        echo "  [themelib] matugen no instalado → generando paleta de respaldo" >&2
        apply_default_colors
    fi
}

# Paleta de respaldo (púrpura Material) si no hay matugen.
apply_default_colors() {
    local waybar_css path
    waybar_css=$(cat <<'EOF'
@define-color surface #211721;
@define-color surface_dim #1c141c;
@define-color surface_bright #3a2f3a;
@define-color surface_variant #4b3f4a;
@define-color on_surface #ece0ea;
@define-color on_surface_variant #cfc2cf;
@define-color surface_container_lowest #1c131c;
@define-color surface_container_low #241a23;
@define-color surface_container #292029;
@define-color surface_container_high #342a33;
@define-color surface_container_highest #3f3440;
@define-color primary #ddb7d8;
@define-color on_primary #3d243d;
@define-color primary_container #553b55;
@define-color on_primary_container #f9d9f4;
@define-color secondary #ddb7d8;
@define-color on_secondary #3d243d;
@define-color secondary_container #553b55;
@define-color on_secondary_container #f9d9f4;
@define-color tertiary #eabda5;
@define-color on_tertiary #422513;
@define-color tertiary_container #5c3b2a;
@define-color on_tertiary_container #ffdbc0;
@define-color error #f2b8b5;
@define-color on_error #601410;
@define-color error_container #8c1d18;
@define-color on_error_container #f9dedc;
@define-color outline #995f9b;
@define-color outline_variant #4b3f4a;
@define-color shadow #000000;
@define-color scrim #000000;
@define-color inverse_surface #ece0ea;
@define-color inverse_on_surface #2f2730;
@define-color inverse_primary #6b4e6a;
EOF
)
    # waybar
    mkdir -p "${HOME}/.config/waybar"
    printf '%s\n' "$waybar_css" > "${HOME}/.config/waybar/colors.css"
    # wofi
    mkdir -p "${HOME}/.config/wofi"
    grep -E "surface|primary|tertiary|outline" "${HOME}/.config/waybar/colors.css" > "${HOME}/.config/wofi/colors.css" || true
    # rofi
    mkdir -p "${HOME}/.config/rofi"
    grep -E "surface|primary|tertiary|outline|on-" "${HOME}/.config/waybar/colors.css" | sed 's/@define-color //; s/;//' > "${HOME}/.config/rofi/colors.rasi" || true
    # hyprland: apuntar a colores fijos vía un conf generado
    mkdir -p "${HOME}/.config/hypr"
    printf '# Material You (fallback)\n$primary = rgba(%sff)\n' "$(extract_hex 'primary')" > "${HOME}/.config/hypr/colors-theme.conf" || true
    # quickshell theming (Appearance lleva toda la paleta; se instancia como tipo)
    mkdir -p "${HOME}/.config/quickshell/m3/theme"
    make_palette_qml "${HOME}/.config/quickshell/m3/theme/Appearance.qml"
    write_m3_qmldir "${HOME}/.config/quickshell/m3/theme/qmldir"
}

# Escribe el qmldir del módulo theme de m3 manteniendo TODOS los módulos
# (no solo Appearance), para que los singletons TimeService y los data
# components sigan resolviéndose tras regenerar la paleta.
write_m3_qmldir() {
    printf 'singleton Appearance 1.0 Appearance.qml\n' > "$1"
    printf 'singleton TimeService 1.0 TimeService.qml\n' >> "$1"
    printf 'SystemInfo 1.0 SystemInfo.qml\n' >> "$1"
    printf 'Weather 1.0 Weather.qml\n' >> "$1"
    printf 'MprisController 1.0 MprisController.qml\n' >> "$1"
    printf 'Visualizer 1.0 Visualizer.qml\n' >> "$1"
}

# Renderiza un QML Appearance (singleton con toda la paleta) desde un colors.css dados.
make_palette_qml() {
    local out="$1"
    {
        echo "pragma Singleton"
        echo "import QtQuick"
        echo ""
        echo "QtObject {"
        while read -r line; do
            if [[ "$line" =~ @define-color[[:space:]]+([a-zA-Z0-9_]+)[[:space:]]+(#[0-9a-fA-F]{6}) ]]; then
                name="${BASH_REMATCH[1]}"; val="${BASH_REMATCH[2]}"
                printf '\treadonly property color %s: "%s"\n' "$name" "$val"
            fi
        done < "${HOME}/.config/waybar/colors.css"
        {
            echo "\tproperty color surfaceGlass: Qt.alpha(surface_container_low, 0.82)"
            echo "\tproperty color surfaceGlassHeavy: Qt.alpha(surface_container, 0.92)"
            echo "\tproperty int pxSmall: 12"
            echo "\tproperty int pxNormal: 14"
            echo "\tproperty int pxMedium: 18"
            echo "\tproperty int pxLarge: 30"
            echo "\tproperty int pxHuge: 64"
            echo "\tproperty int radiusCard: 24"
            echo "\tproperty int radiusButton: 16"
            echo "\tproperty real barHeight: 46"
            echo "\tproperty real cardPadding: 18"
            echo "\tproperty real gap: 12"
        }
        echo "}"
    } > "$out"
}

extract_hex() {
    local name="$1"
    grep -E "@define-color $name " "${HOME}/.config/waybar/colors.css" 2>/dev/null \
        | grep -oE '#[0-9a-fA-F]{6}' | head -1 || echo "#6b4e6a"
}

# Reloja las apps para que tomen el nuevo theme.
reload_apps() {
    pkill -USR2 waybar 2>/dev/null || true
}
