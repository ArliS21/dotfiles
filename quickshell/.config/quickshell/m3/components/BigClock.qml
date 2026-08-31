import QtQuick
import QtQuick.Layouts
import "../theme"

// Widget de reloj grande con fecha (estilo MD3 destacado).
Card {
    id: root

    implicitWidth: 190
    implicitHeight: 190

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Appearance.cardPadding
        spacing: 2

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: TimeService.time
            color: Appearance.on_surface
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 44
            font.weight: Font.Bold
            font.letterSpacing: -2
        }
        Text {
            Layout.alignment: Qt.AlignHCenter
            text: TimeService.longDate
            color: Appearance.on_surface_variant
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 13
        }
    }
}
