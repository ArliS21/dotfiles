#!/usr/bin/env bash

set -euo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
backup_suffix="before-dotfiles-$(date +%Y%m%d-%H%M%S)"
install_packages=false

if [ "${1:-}" = "--install-packages" ]; then
    install_packages=true
fi

backup_existing() {
    local destination="$1"
    if [ -e "$destination" ] || [ -L "$destination" ]; then
        mv -- "$destination" "${destination}.${backup_suffix}"
    fi
}

link_path() {
    local source="$repo_dir/$1"
    local destination="$HOME/$2"
    mkdir -p -- "$(dirname -- "$destination")"
    if [ -L "$destination" ] && [ "$(readlink -- "$destination")" = "$source" ]; then
        return
    fi
    backup_existing "$destination"
    ln -s -- "$source" "$destination"
}

git -C "$repo_dir" submodule update --init --recursive

link_path hypr/.config/hypr .config/hypr
link_path quickshell/.config/quickshell .config/quickshell
link_path btop/.config/btop .config/btop
link_path cava/.config/cava .config/cava
link_path fish/.config/fish .config/fish
link_path fuzzel/.config/fuzzel .config/fuzzel
link_path ghostty/.config/ghostty .config/ghostty
link_path kitty/.config/kitty .config/kitty
link_path matugen/.config/matugen .config/matugen
link_path waywallen/.config/waywallen .config/waywallen
link_path gtk/.config/gtk-3.0 .config/gtk-3.0
link_path gtk/.config/gtk-4.0 .config/gtk-4.0
link_path dolphin/.config/dolphinrc .config/dolphinrc
link_path kde/.config/kdeglobals .config/kdeglobals
link_path kde/.config/mimeapps.list .config/mimeapps.list
link_path illogical-impulse/.config/illogical-impulse/config.json .config/illogical-impulse/config.json
link_path home/.bashrc .bashrc
link_path home/.bash_profile .bash_profile
link_path home/.bash_logout .bash_logout

while IFS= read -r -d '' unit_file; do
    relative_unit="${unit_file#"$repo_dir/systemd/.config/systemd/user/"}"
    link_path "systemd/.config/systemd/user/$relative_unit" ".config/systemd/user/$relative_unit"
done < <(find "$repo_dir/systemd/.config/systemd/user" -type f -print0)

overlay_dir="$repo_dir/quickshell/overrides/end4-pC"
end4_dir="$repo_dir/quickshell/.config/quickshell/end4-pC"
cp -- "$overlay_dir/modules-ii-background-Background.qml" "$end4_dir/modules/ii/background/Background.qml"
cp -- "$overlay_dir/switchwall.sh" "$end4_dir/scripts/colors/switchwall.sh"
cp -- "$overlay_dir/waywallen-theme-sync.sh" "$end4_dir/scripts/colors/waywallen-theme-sync.sh"
cp -- "$overlay_dir/GpuUsage.qml" "$end4_dir/services/GpuUsage.qml"
cp -- "$overlay_dir/Resources.qml" "$end4_dir/modules/ii/bar/Resources.qml"
cp -- "$overlay_dir/ResourcesPopup.qml" "$end4_dir/modules/ii/bar/ResourcesPopup.qml"
cp -- "$overlay_dir/PersonalConfig.qml" "$end4_dir/modules/ii/settings/pages/PersonalConfig.qml"
cp -- "$overlay_dir/SettingsContent.qml" "$end4_dir/modules/ii/settings/SettingsContent.qml"
cp -- "$overlay_dir/personal-settings.py" "$end4_dir/scripts/personal-settings.py"

install_from_file() {
    local package_file="$1"
    shift
    mapfile -t package_names < <(sed -e '/^[[:space:]]*#/d' -e '/^[[:space:]]*$/d' "$package_file")
    [ "${#package_names[@]}" -gt 0 ] || return 0
    "$@" "${package_names[@]}"
}

if [ "$install_packages" = true ]; then
    mapfile -t official_packages < <(sed -e '/^[[:space:]]*#/d' -e '/^[[:space:]]*$/d' "$repo_dir/packages/desktop-official.txt")
    sudo pacman -S --needed --noconfirm "${official_packages[@]}"

    if command -v yay >/dev/null 2>&1; then
        install_from_file "$repo_dir/packages/desktop-aur.txt" yay -S --needed --noconfirm
    elif command -v paru >/dev/null 2>&1; then
        install_from_file "$repo_dir/packages/desktop-aur.txt" paru -S --needed --noconfirm
    else
        echo "No se encontró yay ni paru; revisa packages/desktop-aur.txt."
    fi

    if command -v flatpak >/dev/null 2>&1; then
        flatpak --user remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
        install_from_file "$repo_dir/packages/flatpak.txt" flatpak install --user -y flathub
    else
        echo "Flatpak no está instalado; revisa packages/flatpak.txt."
    fi
fi

systemctl --user daemon-reload 2>/dev/null || true

echo "Dotfiles instalados desde $repo_dir"
echo "Revisa los archivos *.${backup_suffix} si se creó algún respaldo."
