import QtQuick
import QtQuick.Layouts
import "../theme"

// Píldora MD3 con fecha + hora (hora en cápsula primaria).
Rectangle {
    id: root

    implicitWidth: row.implicitWidth + 18
    implicitHeight: 28
    radius: Appearance.radiusButton
    color: Appearance.surface_container_high

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 8

        Text {
            text: TimeService.longDate
            color: Appearance.on_surface_variant
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 11
            anchors.verticalCenter: parent.verticalCenter
        }

        Rectangle {
            implicitWidth: hourText.implicitWidth + 12
            implicitHeight: 20
            radius: 10
            color: Appearance.primary
            anchors.verticalCenter: parent.verticalCenter
            Text {
                id: hourText
                anchors.centerIn: parent
                text: TimeService.time.split(" ")[0]
                color: Appearance.on_primary
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 12
                font.weight: Font.Bold
            }
        }
    }
}
