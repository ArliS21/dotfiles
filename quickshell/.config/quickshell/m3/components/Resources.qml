import QtQuick
import QtQuick.Layouts
import "../theme"

// Tarjetas de recursos (CPU/RAM/disco) apiladas en columna, estilo MD3,
// como las celdas cuadradas de la referencia (17% CPU / 55% Disk …).
ColumnLayout {
    id: root

    property var sys: SystemInfo
    spacing: 12

    ResourceCard {
        icon: "󰻠"
        label: "CPU"
        value: root.sys?.cpuLabel ?? "0%"
        tint: Appearance.primary
        Layout.fillWidth: true
    }
    ResourceCard {
        icon: "󰍛"
        label: "RAM"
        value: root.sys?.memLabel ?? "0%"
        tint: Appearance.tertiary
        Layout.fillWidth: true
    }
    ResourceCard {
        icon: "󰋊"
        label: "DISCO"
        value: root.sys ? Math.round(root.sys.diskPct) + "%" : "0%"
        tint: Appearance.secondary_container
        Layout.fillWidth: true
    }
}
