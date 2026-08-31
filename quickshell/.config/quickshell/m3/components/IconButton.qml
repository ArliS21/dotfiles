import QtQuick
import "../theme"

// Botón de icono tipo MD3 (círculo con estado hover/activo).
Rectangle {
    id: root

    property string icon: ""
    property color iconColor: Appearance.on_surface_variant
    property color hoverColor: Qt.alpha(Appearance.on_surface_variant, 0.12)
    property color activeColor: Appearance.primary_container
    property int iconSize: 18
    property bool active: false
    signal clicked()

    readonly property real rad: Math.min(width, height) / 2

    width: 34
    height: 34
    radius: rad
    color: active ? activeColor : (hover.hovered ? hoverColor : "transparent")

    Behavior on color { ColorAnimation { duration: 140 } }

    Text {
        anchors.centerIn: parent
        text: root.icon
        color: active ? Appearance.on_primary_container : root.iconColor
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: root.iconSize
    }

    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
    TapHandler {
        onTapped: root.clicked()
        cursorShape: Qt.PointingHandCursor
    }
}
