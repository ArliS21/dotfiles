local home_dir = os.getenv("HOME")

-- Wayland
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- Applications
local function split_path_list(value)
    local result = {}
    for path in value:gmatch("[^:]+") do
        result[#result + 1] = path
    end
    return result
end

local xdg_data_dirs_old = os.getenv("XDG_DATA_DIRS") or ""
local xdg_data_dirs = {
    home_dir .. "/.local/share/flatpak/exports/share",
    "/var/lib/flatpak/exports/share",
    "/usr/local/share",
    "/usr/share",
}
local xdg_data_dirs_seen = {}
for _, path in ipairs(xdg_data_dirs) do
    xdg_data_dirs_seen[path] = true
end
for _, path in ipairs(split_path_list(xdg_data_dirs_old)) do
    if not xdg_data_dirs_seen[path] then
        xdg_data_dirs_seen[path] = true
        xdg_data_dirs[#xdg_data_dirs + 1] = path
    end
end
hl.env("XDG_DATA_DIRS", table.concat(xdg_data_dirs, ":"))

-- Themes
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "kde")
hl.env("XDG_MENU_PREFIX", "plasma-")

-- Virtual environment
hl.env("ILLOGICAL_IMPULSE_VIRTUAL_ENV", home_dir .. "/.local/state/quickshell/.venv")
