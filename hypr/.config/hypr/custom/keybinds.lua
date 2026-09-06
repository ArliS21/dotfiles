hl.bind("CTRL+SUPER+ALT+Slash", hl.dsp.exec_cmd("xdg-open ~/.config/hypr/custom/keybinds.lua"), {description = "Edit user keybinds"} )

-- Secondary monitor: HDMI-A-1
hl.bind("SUPER + SHIFT + F11", hl.dsp.exec_cmd("hyprctl eval 'hl.monitor({ output = \"HDMI-A-1\", disabled = true })'"),
    { description = "Monitor: Disable secondary" })
hl.bind("SUPER + SHIFT + F12", hl.dsp.exec_cmd("hyprctl eval 'hl.monitor({ output = \"HDMI-A-1\", disabled = false, mode = \"1920x1080@60.00Hz\", position = \"4664x234\", scale = 1 })'"),
    { description = "Monitor: Enable secondary" })
