import QtQuick
import Quickshell
import Quickshell.Io
import QtQuick.Layouts
import "theme"
import "components/"

// Dock inferior MD3 (estilo end4-pC): launcher + workspaces + visualizador
// + media + sistema + audio + reloj, en una franja al pie del monitor.
PanelWindow {
    id: bar

    anchors {
        bottom: true
        left: true
        right: true
    }
    implicitHeight: Appearance.barHeight
    color: "transparent"

    property var sys: SystemInfo
    property var media: MprisController
    property var viz: Visualizer
    property var widgetScreen: null
    screen: widgetScreen

    // Lanzador externo (wofi ya está tematizado con la paleta Material You).
    Item {
        visible: false
        Process { id: launcherProc; command: []; running: false }
    }

    RowLayout {
        width: parent.width
        height: parent.height
        anchors.margins: 10
        spacing: 10

        // ── Izquierda: launcher + workspaces ──
        RowLayout {
            spacing: 6
            IconButton {
                icon: "󰣇"
                iconColor: Appearance.on_surface
                iconSize: 20
                onClicked: {
                    launcherProc.command = ["bash","-c","wofi --show drun --prompt 'Launcher'"]
                    launcherProc.running = true
                }
            }
            Workspaces {}
        }

        // ── Centro: visualizador ──
        Item {
            Layout.fillWidth: true
            implicitHeight: Appearance.barHeight - 14
            VisualizerBars {
                anchors.centerIn: parent
                viz: bar.viz
            }
        }

        // ── Derecha: media + sistema + audio + reloj ──
        RowLayout {
            spacing: 6
            MediaMini { media: bar.media }
            SysIcon { icon: ""; text: bar.sys?.cpuLabel ?? ""; tint: Appearance.primary }
            SysIcon { icon: ""; text: bar.sys?.memLabel ?? ""; tint: Appearance.tertiary }
            AudioIcon {}
            ClockPill { }
        }
    }
}
