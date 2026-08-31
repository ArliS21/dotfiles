import QtQuick
import QtQuick.Layouts
import "../theme"

// Tarjeta de clima MD3.
Card {
    id: root

    property var weather: Weather

    implicitWidth: 250
    implicitHeight: content.implicitHeight + Appearance.cardPadding * 2

    ColumnLayout {
        id: content
        anchors.fill: parent
        anchors.margins: Appearance.cardPadding
        spacing: 6

        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            Text {
                text: root.weather?.conditionIcon ?? ""
                color: Appearance.primary
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 26
            }
            ColumnLayout {
                spacing: 0
                Text {
                    text: (root.weather?.temp ?? 0) + "°C"
                    color: Appearance.primary
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 30
                    font.weight: Font.Bold
                }
                Text {
                    text: root.weather?.city ?? "—"
                    color: Appearance.on_surface_variant
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 12
                }
            }
            Item { Layout.fillWidth: true }
            ColumnLayout {
                spacing: 2
                Text {
                    text: root.weather?.condition ?? "…"
                    color: Appearance.on_surface
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 13
                }
                Text {
                    text: "Viento " + (root.weather?.wind ?? 0) + " km/h"
                    color: Appearance.on_surface_variant
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 11
                }
            }
        }

        // separador + humedad
        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Qt.alpha(Appearance.outline_variant, 0.35)
            Layout.topMargin: 4
            Layout.bottomMargin: 4
        }
        RowLayout {
            spacing: 10
            Text {
                text: "Humedad " + (root.weather?.humidity ?? 0) + "%"
                color: Appearance.on_surface_variant
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 11
            }
        }
    }
}
