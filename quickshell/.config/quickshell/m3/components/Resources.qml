import QtQuick
import QtQuick.Layouts
import "../theme"

// Tarjetas de recursos (CPU/RAM/disco) por separado, estilo MD3.
Row {
    id: root

    property var sys: SystemInfo
    spacing: 10

    ResourceCard {
        icon: ""
        label: "CPU"
        value: root.sys?.cpuLabel ?? "0%"
        tint: Appearance.primary
    }
    ResourceCard {
        icon: ""
        label: "RAM"
        value: root.sys?.memLabel ?? "0%"
        tint: Appearance.tertiary
    }
    ResourceCard {
        icon: ""
        label: "DISCO"
        value: root.sys ? Math.round(root.sys.diskPct) + "%" : "0%"
        tint: Appearance.secondary_container
    }
}
