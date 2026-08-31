# 🌈 Material You Theme Engine · dotfiles

Este repo contiene el theme Material You dinámico de tu sistema: **waybar**, **launcher (wofi)** y **widgets de escritorio (Quickshell)**, todos coloreados a partir del **wallpaper** en tiempo real.

> Todo se regenera al cambiar el fondo: modo, barra, launcher y widgets cambian de color al instante.

---

## 🧩 Qué hay aquí

| Componente | Ruta | Descripción |
|---|---|---|
| **Tema (matugen)** | `matugen/` | Genera la paleta Material You desde el wallpaper e inyecta tokens a cada app |
| **Waybar** | `waybar/` | Barra superior estilo Material 3 (píldoras flotantes) |
| **Launcher** | `wofi/` | Menú de apps / popups estilo Material |
| **Widgets** | `quickshell/.../widgets/` | Reloj, CPU/RAM y calendario flotando sobre el escritorio |
| **Hyprland** | `hypr/` | Config + autostart + keybinds |
| **Fondos** | `wallpapers/` | Carpeta de wallpapers |

---

## ⚙️ Requisitos

```sh
sudo pacman -S matugen jq hyprpaper quickshell waybar wofi
```

---

## ▶️ Uso

```sh
# aplicar el siguiente fondo aleatorio + re-tematizar todo
themer

# fondo concreto
themer /ruta/al/wallpaper.jpg

# reusar el fondo actual (regenera tema)
themer -r

# siguiente / anterior fondo (ciclo)
themer --next
themer --prev
```

Todos los colores de waybar, wofi y los widgets se regeneran automáticamente.
`themer` está en `~/.local/bin` (symlink a `dotfiles/matugen/themer.sh`).

---

## 🔑 Atajos

| Tecla | Acción |
|---|---|
| `SUPER + SHIFT + W` | Fondo aleatorio + retema |
| `SUPER + SHIFT + B` | Siguiente fondo |
| `SUPER + SHIFT + N` | Fondo anterior |
| `SUPER + A` | Launcher (wofi) |
| `SUPER + SPACE` | Launcher (walker) |

---

## 🎬 Cómo funciona el ciclo de color

```
wallpaper ──▶ matugen ──▶ tokens (colors.css / Palette.qml) ──▶ apps
                       (waybar, wofi, rofi, hyprland, quickshell)
```

- `matugen` extrae el color fuente del fondo y genera la paleta Material 3 (dark).
- Los **templates** están en `matugen/.config/matugen/templates/`; edítalos para cambiar qué token genera cada app.
- El mapeo de colores Material → nombressemánticos de waybar está en `waybar/.config/waybar/style.css` (bloque `@define-color`).

> Ajusta la generación en `matugen/.config/matugen/config.toml` (`prefer`, `contrast`, esquema).

---

## 🪄 Recuperar el sistema (después de re-instalar)

```sh
# 1) clonar / restaurar dotfiles
git clone <tu-repo> ~/dotfiles
cd ~/dotfiles

# 2) crear symlinks
ln -sfn ~/dotfiles/hypr/.config/hypr   ~/.config/hypr
ln -sfn ~/dotfiles/quickshell/.config/quickshell ~/.config/quickshell
ln -sfn ~/dotfiles/waybar/.config/waybar ~/.config/waybar
ln -sfn ~/dotfiles/wofi/.config/wofi   ~/.config/wofi
ln -sfn ~/dotfiles/matugen/.config/matugen ~/.config/matugen
ln -sfn ~/dotfiles/matugen/themer.sh   ~/.local/bin/themer

# 3) instalar deps
sudo pacman -S matugen jq hyprpaper

# 4) generar el primer tema (crea colors.css, Palette.qml, etc.)
themer -r
```

El autostart de `hyprland.lua` ya lanza `hyprpaper`, `themer -r` y los widgets.

---

## 🗂️ Notas

- Los archivos **generados** (`colors.css`, `Palette.qml`, `colors.rasi`, `colors-theme.conf`) están en `.gitignore` porque cambian con cada fondo. Se regeneran con `themer -r`.
- Los **templates** y la configuración sí se versionan.
