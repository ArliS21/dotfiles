import QtQuick
import Quickshell.Services.Pipewire
import "../theme"

// Icono de audio (volumen/silencio) usando Pipewire.
Rectangle {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool muted: sink ? sink.mute : false
    readonly property int volume: sink ? Math.round(sink.volume) : 0

    implicitWidth: 32
    implicitHeight: 28
    radius: Appearance.radiusButton
    color: hover.hovered ? Qt.alpha(Appearance.on_surface_variant, 0.10) : "transparent"

    Text {
        anchors.centerIn: parent
        text: root.muted ? "" : (root.volume === 0 ? "" : "")
        color: root.muted ? Appearance.outline : Appearance.on_surface_variant
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 13
    }
    HoverHandler { id: hover }
    TapHandler {
        onTapped: {
            if (root.sink) root.sink.mute = !root.sink.mute
        }
    }
}
