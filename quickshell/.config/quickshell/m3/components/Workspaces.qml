import QtQuick
import Quickshell.Hyprland
import "../theme"

// Píldoras de workspaces (Hyprland).
Row {
    id: root

    spacing: 6

    Repeater {
        id: rep
        model: Hyprland.workspaces.length ? Hyprland.workspaces : [{ id: 1, name: "1" }, { id: 2, name: "2" }, { id: 3, name: "3" }, { id: 4, name: "4" }, { id: 5, name: "5" }]

        delegate: Rectangle {
            required property var modelData
            readonly property int wid: modelData.id ?? 0

            width: 30
            height: 28
            radius: 14
            color: modelData.active
                   ? Appearance.primary_container
                   : (hover.hovered ? Qt.alpha(Appearance.on_surface_variant, 0.12) : "transparent")

            Text {
                anchors.centerIn: parent
                text: modelData.name ?? (wid || "")
                color: modelData.active ? Appearance.on_primary_container : Appearance.on_surface_variant
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 13
                font.bold: modelData.active
            }

            HoverHandler { id: hover }
            TapHandler {
                onTapped: Hyprland.dispatch("workspace " + (modelData.name ?? wid))
            }
        }
    }
}
