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

Después de instalar las dependencias de `packages/official.txt`,
`packages/aur.txt` y `packages/flatpak.txt`, reinicia la sesión gráfica.

### Qué no se versiona

No se suben cookies, historiales, bases de datos, tokens, credenciales, claves,
cachés ni binarios compilados. Los colores generados por Matugen se regeneran
desde sus plantillas al aplicar un wallpaper.

Los cambios locales sobre el submódulo `end4-pC` están guardados en
`quickshell/overrides/end4-pC/` y el instalador los reaplica después de
inicializar el submódulo.
