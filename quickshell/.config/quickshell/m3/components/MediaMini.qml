import QtQuick
import "../theme"

// Píldora de reproductor en la barra.
Rectangle {
    id: root

    property var media
    readonly property string title: (media?.title || "").trim()

    visible: root.title !== ""
    implicitWidth: mediaRow.implicitWidth + 24
    implicitHeight: 28
    radius: Appearance.radiusButton
    color: Qt.alpha(Appearance.surface_container_high, 0.85)

    Row {
        id: mediaRow
        anchors.centerIn: parent
        spacing: 6
        Text {
            text: "懶"
            color: Appearance.primary
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 13
        }
        Text {
            text: root.title
            color: Appearance.on_surface
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 12
            elide: Text.ElideRight
            width: Math.min(implicitWidth, 180)
        }
    }
}
