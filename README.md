## Dotfiles

Configuración reproducible del escritorio Arch/Hyprland: Hyprland, Quickshell,
Waywallen, Material You, terminales, shell, servicios de usuario y listas de
paquetes.

### Restaurar en otro equipo

```sh
git clone --recurse-submodules git@github.com:ArliS21/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

El instalador crea enlaces simbólicos hacia `~/.config`, `~/.local/bin`,
`~/.local/share` y los archivos de inicio de Bash. Si encuentra un archivo
existente, lo conserva con el sufijo `.before-dotfiles-<fecha>`.

Para instalar las aplicaciones principales junto con la configuración, usa:

```sh
./install.sh --install-packages
```

Eso instala `packages/desktop-official.txt`, `packages/desktop-aur.txt` y
`packages/flatpak.txt`. Las listas `official.txt` y `aur.txt` conservan el
inventario completo de esta máquina; `packages/manual.txt` documenta Waywallen,
que actualmente no pertenece a ningún paquete pacman/AUR.

Después de instalar las dependencias, reinicia la sesión gráfica.

### Qué no se versiona

No se suben cookies, historiales, bases de datos, tokens, credenciales, claves,
cachés ni binarios compilados. Los colores generados por Matugen se regeneran
desde sus plantillas al aplicar un wallpaper.

Los cambios locales sobre el submódulo `end4-pC` están guardados en
`quickshell/overrides/end4-pC/` y el instalador los reaplica después de
inicializar el submódulo.

Waywallen es el compositor de fondos activo. OpenWallpaper y el servicio
directo de Wallpaper Engine no se restauran porque ya no forman parte de tu
flujo actual.
