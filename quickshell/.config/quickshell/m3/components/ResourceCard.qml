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

    implicitWidth: 96
    implicitHeight: 96

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 4

        Text {
            text: root.icon
            color: root.tint
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 16
            Layout.alignment: Qt.AlignHCenter
        }
        Text {
            text: root.value
            color: Appearance.on_surface
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 22
            font.weight: Font.Bold
            Layout.alignment: Qt.AlignHCenter
        }
        Text {
            text: root.label
            color: Appearance.on_surface_variant
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 10
            Layout.alignment: Qt.AlignHCenter
        }
    }
}
