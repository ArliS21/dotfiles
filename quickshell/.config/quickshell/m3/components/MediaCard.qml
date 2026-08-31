import QtQuick
import QtQuick.Layouts
import "../theme"

// Widget de reproductor MD3 (art + título + controles + barra de progreso).
Card {
    id: root

    property var media: MprisController
    readonly property bool active: media.title !== ""

    implicitWidth: 300
    implicitHeight: active ? contentCol.implicitHeight + Appearance.cardPadding * 2 : 90

    visible: active
    color: Appearance.surface_container_high

    ColumnLayout {
        id: contentCol
        anchors.fill: parent
        anchors.margins: Appearance.cardPadding
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            spacing: 14

            // Carátula
            Rectangle {
                Layout.preferredWidth: 74
                Layout.preferredHeight: 74
                radius: 14
                color: Appearance.primary_container
                clip: true
                Image {
                    anchors.fill: parent
                    fillMode: Image.PreserveAspectCrop
                    source: root.media.artUrl
                    visible: status === Image.Ready
                }
                Text {
                    anchors.centerIn: parent
                    visible: root.media.artUrl === "" || parent.status !== Image.Ready
                    text: "懶"
                    color: Appearance.primary
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 30
                }
            }

            // Título / artista
            ColumnLayout {
                spacing: 2
                Text {
                    text: root.media.title
                    color: Appearance.on_surface
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 14
                    font.weight: Font.Bold
                    elide: Text.ElideRight
                    width: Math.min(implicitWidth, 200)
                }
                Text {
                    text: root.media.artist
                    color: Appearance.on_surface_variant
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 12
                    elide: Text.ElideRight
                    width: Math.min(implicitWidth, 200)
                }
            }
            Item { Layout.fillWidth: true }
        }

        // Controles
        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            Item { Layout.fillWidth: true }
            IconButton {
                icon: ""
                iconSize: 20
                enabled: root.media.canPrev
                onClicked: root.media.prev()
            }
            IconButton {
                icon: root.media.isPlaying ? "" : ""
                iconSize: 24
                iconColor: Appearance.primary
                onClicked: root.media.toggle()
            }
            IconButton {
                icon: ""
                iconSize: 20
                enabled: root.media.canNext
                onClicked: root.media.next()
            }
            Item { Layout.fillWidth: true }
        }

        // Barra de progreso (estática por ahora)
        Rectangle {
            Layout.fillWidth: true
            height: 4
            radius: 2
            color: Qt.alpha(Appearance.outline_variant, 0.4)
            Rectangle {
                width: parent.width * 0.35
                height: parent.height
                radius: 2
                color: Appearance.primary
            }
        }
    }
}
