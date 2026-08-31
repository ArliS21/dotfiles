import QtQuick
import QtQuick.Layouts
import "../theme"

// Tarjeta individual de recurso.
Card {
    id: root

    property string icon: ""
    property string label: ""
    property string value: "0%"
    property color tint: Appearance.primary

    implicitWidth: 82
    implicitHeight: 84

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 6

        Text {
            text: root.icon
            color: root.tint
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 18
        }
        Text {
            text: root.value
            color: Appearance.on_surface
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 20
            font.weight: Font.Bold
        }
        Text {
            text: root.label
            color: Appearance.on_surface_variant
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 11
        }
    }
}
