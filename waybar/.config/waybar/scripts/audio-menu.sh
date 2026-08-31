#!/usr/bin/env bash
# Menú de audio (estilo Control Center): salida, entrada y silencio.
DIR="$(dirname "$(readlink -f "$0")")"
# shellcheck source=popup-common.sh
source "$DIR/popup-common.sh"

items=()
act=()

pretty() {
    local desc="$2"
    if [ -n "$desc" ]; then echo "$desc"; return; fi
    local n="$1"
    n="${n#alsa_output.pci-}"; n="${n#alsa_input.pci-}"
    n="${n#bluez_sink.}"; n="${n#bluez_source.}"
    echo "${n//_/ }"
}

def_sink=$(pactl get-default-sink 2>/dev/null)
def_src=$(pactl get-default-source 2>/dev/null | sed 's/\.monitor$//')

items+=("󰓃  Salida actual"); act+=("")
while IFS=$'\t' read -r name desc; do
    [ -n "$name" ] || continue
    p=$(pretty "$name" "$desc")
    m="○ "; [ "$name" = "$def_sink" ] && m="● "
    items+=("$m  $p");  act+=("sink:$name")
done < <(pactl list sinks 2>/dev/null | awk '
    /^Sink #/ { if(n!=""){print n"\t"d}; n=""; d="" }
    /^[[:space:]]*Name:/ {n=$2}
    /^[[:space:]]*Description:/ {sub(/^[[:space:]]*Description:[[:space:]]*/,""); d=$0}
    END { if(n!="") print n"\t"d }')

items+=("󰍬  Entrada actual"); act+=("")
while IFS=$'\t' read -r name desc; do
    [ -n "$name" ] || continue
    [[ "$name" == *.monitor ]] && continue
    p=$(pretty "$name" "$desc")
    m="○ "; [ "$name" = "$def_src" ] && m="● "
    items+=("$m  $p");  act+=("source:$name")
done < <(pactl list sources 2>/dev/null | awk '
    /^Source #/ { if(n!=""){print n"\t"d}; n=""; d="" }
    /^[[:space:]]*Name:/ {n=$2}
    /^[[:space:]]*Description:/ {sub(/^[[:space:]]*Description:[[:space:]]*/,""); d=$0}
    END { if(n!="") print n"\t"d }')

items+=("󰝟  Silenciar / activar sonido"); act+=("mute")

sel=$(wofi_popup "Audio" 2>/dev/null)
[ -z "$sel" ] && exit 0
idx=$(pick_index "$sel")
[ "$idx" = "-1" ] && exit 0

a=${act[$idx]}
case "$a" in
    sink:*)   pactl set-default-sink "${a#sink:}"     >/dev/null 2>&1 ;;
    source:*) pactl set-default-source "${a#source:}" >/dev/null 2>&1 ;;
    mute)     pactl set-sink-mute @DEFAULT_SINK@ toggle >/dev/null 2>&1 ;;
esac
