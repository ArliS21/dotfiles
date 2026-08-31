import QtQuick.Layouts
import QtQuick
import "../theme"

// Letras de la canción (línea actual destacada). Estadística simple por ahora.
Card {
    id: root

    property var media: MprisController
    readonly property bool active: media.title !== ""

    implicitWidth: 300
    implicitHeight: 74
    visible: active

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 4
        Text {
            text: "♪ " + media.title
            color: Appearance.primary
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 13
            elide: Text.ElideRight
            width: parent.width
        }
        Text {
            text: "Letra disponible al reproducir con un reproductor que la exponga."
            color: Appearance.on_surface_variant
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 11
            wrapMode: Text.WordWrap
        }
    }
}
