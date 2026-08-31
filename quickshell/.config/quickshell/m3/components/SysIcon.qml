import QtQuick
import "../theme"

// Icono + etiqueta de sistema.
Rectangle {
    id: root

    property string icon: ""
    property string text: ""
    property color tint: Appearance.on_surface_variant

    implicitWidth: root.text !== "" ? iconRow.implicitWidth + 16 : 30
    implicitHeight: 28
    radius: Appearance.radiusButton
    color: hover.hovered ? Qt.alpha(Appearance.on_surface_variant, 0.10) : "transparent"

    Row {
        id: iconRow
        anchors.centerIn: parent
        spacing: 5
        Text {
            text: root.icon
            color: root.tint
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 13
        }
        Text {
            visible: root.text !== ""
            text: root.text
            color: Appearance.on_surface_variant
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 12
        }
    }
    HoverHandler { id: hover }
}
