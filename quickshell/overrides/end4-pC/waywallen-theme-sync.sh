#!/usr/bin/env bash

set -u

XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

WAYWALLEN_DB="$XDG_DATA_HOME/waywallen/waywallen-v2.db"
WAYWALLEN_BUS="org.waywallen.waywallen.Daemon"
WAYWALLEN_OBJECT="/org/waywallen/waywallen/Daemon"
WAYWALLEN_INTERFACE="org.waywallen.waywallen.Daemon1"
SWITCHWALL="$HOME/dotfiles/quickshell/.config/quickshell/end4-pC/scripts/colors/switchwall.sh"
VENV="${ILLOGICAL_IMPULSE_VIRTUAL_ENV:-$XDG_STATE_HOME/quickshell/.venv}"
THEME_CACHE="$XDG_CACHE_HOME/quickshell/waywallen-theme"
THEME_STATE="$XDG_STATE_HOME/quickshell/user/generated/waywallen-theme.id"
LOG_FILE="$XDG_STATE_HOME/quickshell/user/generated/waywallen-theme.log"

mkdir -p "$THEME_CACHE" "$(dirname "$THEME_STATE")"

# A second instance must not run matugen at the same time as this one.
exec 9>"$XDG_RUNTIME_DIR/quickshell-waywallen-theme-sync.lock"
flock -n 9 || exit 0

log() {
    printf '[waywallen-theme-sync] %s\n' "$*" >> "$LOG_FILE"
}

current_wallpaper_id() {
    busctl --user get-property "$WAYWALLEN_BUS" "$WAYWALLEN_OBJECT" \
        "$WAYWALLEN_INTERFACE" CurrentWallpaperId 2>/dev/null \
        | sed -n 's/^s "\([0-9][0-9]*\)"$/\1/p'
}

wallpaper_preview_path() {
    local id="$1"
    local path

    [[ "$id" =~ ^[0-9]+$ ]] || return 1
    [[ -r "$WAYWALLEN_DB" ]] || return 1

    path=$(sqlite3 -noheader -batch "$WAYWALLEN_DB" \
        "SELECT l.path || '/' || COALESCE(NULLIF(i.preview_path, ''), i.path)
         FROM item AS i
         JOIN library AS l ON l.id = i.library_id
         WHERE i.id = $id
         LIMIT 1;" 2>/dev/null) || return 1

    [[ -f "$path" ]] || return 1
    printf '%s\n' "$path"
}

make_theme_image() {
    local source="$1"
    local id="$2"
    local output="$THEME_CACHE/$id.png"
    local lower_source="${source,,}"

    case "$lower_source" in
        *.gif|*.webp)
            magick "${source}[0]" -strip -colorspace sRGB -resize '1920x1920>' "$output" 2>/dev/null
            ;;
        *.mp4|*.webm|*.mkv|*.avi|*.mov)
            ffmpeg -y -loglevel error -i "$source" -frames:v 1 -vf 'scale=1920:1920:force_original_aspect_ratio=decrease' "$output"
            ;;
        *)
            magick "$source" -strip -colorspace sRGB -resize '1920x1920>' "$output" 2>/dev/null
            ;;
    esac

    [[ -s "$output" ]] || return 1
    printf '%s\n' "$output"
}

sync_current_wallpaper() {
    local id source theme_image previous_id

    id="$(current_wallpaper_id)"
    if [[ -z "$id" ]]; then
        log 'Waywallen is not ready; waiting for its D-Bus name.'
        return 0
    fi

    previous_id=""
    [[ -f "$THEME_STATE" ]] && previous_id="$(<"$THEME_STATE")"
    [[ "$id" == "$previous_id" && -s "$XDG_STATE_HOME/quickshell/user/generated/colors.json" ]] && return 0

    source="$(wallpaper_preview_path "$id")" || {
        log "No usable preview found for wallpaper ID $id."
        return 0
    }

    theme_image="$(make_theme_image "$source" "$id")" || {
        log "Could not create a color sample from $source."
        return 0
    }

    export ILLOGICAL_IMPULSE_VIRTUAL_ENV="$VENV"
    if "$SWITCHWALL" --quickshell-only --image "$theme_image" >> "$LOG_FILE" 2>&1; then
        printf '%s\n' "$id" > "$THEME_STATE"
        log "Applied Quickshell palette from Waywallen wallpaper ID $id ($source)."
    else
        log "Color generation failed for Waywallen wallpaper ID $id ($source)."
    fi
}

sync_current_wallpaper

while IFS= read -r line; do
    # Waywallen emits PropertiesChanged for CurrentWallpaperId. Syncing on
    # other property changes is harmless because the ID state file de-dupes it.
    if [[ "$line" == *'PropertiesChanged'* ]]; then
        sleep 1
        sync_current_wallpaper
    fi
done < <(
    gdbus monitor --session \
        --dest "$WAYWALLEN_BUS" \
        --object-path "$WAYWALLEN_OBJECT" 2>/dev/null
)

exit 1
