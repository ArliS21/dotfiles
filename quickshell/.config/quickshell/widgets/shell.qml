import Quickshell
import Quickshell.Io
import QtQuick
import "components/"
import "CalendarWidget.qml"
import "theme" as T

ShellRoot {
    id: root

    T.Palette { id: pal }

    // ────────────────────────────────────────────────────────────
    //  Datos de sistema (CPU / RAM)
    // ────────────────────────────────────────────────────────────
    property string memTotal: ""
    property string memAvail: ""
    property int cpuPct: 0

    Process {
        id: sysProc
        command: ["bash", "-c",
            "grep MemTotal /proc/meminfo | awk '{print $2}'; grep MemAvailable /proc/meminfo | awk '{print $2}'; top -bn1 | grep '%Cpu' | tr -d ' ' | awk -F: '{print $2}' | awk -F, '{print $1}'"]
        stdout: SplitParser {
            onRead: data => {
                let l = data.trim().split("\n")
                if (l.length >= 3) {
                    memTotal = l[0].trim()
                    memAvail = l[1].trim()
                    cpuPct = Math.round(parseFloat(l[2]) || 0)
                }
            }
        }
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        onTriggered: sysProc.running = true
    }
    Component.onCompleted: sysProc.running = true

    // ────────────────────────────────────────────────────────────
    //  Reloj
    // ────────────────────────────────────────────────────────────
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            clockText.text = Qt.formatTime(new Date(), "hh:mm:ss")
            dateText.text = Qt.formatDate(new Date(), "dddd d 'de' MMMM")
        }
    }

    // ────────────────────────────────────────────────────────────
    //  Widgets (PanelWindow transparente flotando sobre el escritorio)
    // ────────────────────────────────────────────────────────────
    PanelWindow {
        anchors { bottom: true; left: true }
        implicitWidth: 340
        implicitHeight: 470
        color: "transparent"

        // padding que separa los widgets del borde de la pantalla
        Item {
            anchors.fill: parent
            anchors.margins: 18

            Column {
                anchors.fill: parent
                spacing: 14

                // Reloj + fecha
                Card {
                    width: parent.width
                    implicitHeight: 150
                    cardColor: pal.surface_container_low
                    borderColor: pal.outline_variant
                    Column {
                        anchors.fill: parent
                        anchors.margins: 22
                        spacing: 2
                        Text {
                            id: clockText
                            text: "00:00"
                            color: pal.on_surface
                            font.pixelSize: 48
                            font.weight: Font.Bold
                        }
                        Text {
                            id: dateText
                            text: ""
                            color: pal.on_surface_variant
                            font.pixelSize: 15
                        }
                    }
                }

                // Sistema
                Card {
                    width: parent.width
                    implicitHeight: 150
                    cardColor: pal.surface_container_low
                    borderColor: pal.outline_variant
                    Column {
                        anchors.fill: parent
                        anchors.margins: 22
                        spacing: 16
                        Row {
                            spacing: 20
                            Column {
                                spacing: 2
                                Text { text: "CPU"; color: pal.on_surface_variant; font.pixelSize: 13 }
                                Text { text: cpuPct + "%"; color: pal.primary; font.pixelSize: 28; font.weight: Font.Bold }
                            }
                            Column {
                                spacing: 2
                                Text { text: "RAM"; color: pal.on_surface_variant; font.pixelSize: 13 }
                                Text { text: root.memPct(); color: pal.tertiary; font.pixelSize: 28; font.weight: Font.Bold }
                            }
                        }
                    }
                }

                // Calendario
                CalendarWidget {
                    width: parent.width
                    bgColor: pal.surface_container_low
                    borderColor: pal.outline_variant
                    fg: pal.on_surface
                    fgDim: pal.on_surface_variant
                    accent: pal.primary
                    accentText: pal.on_primary
                }
            }
        }
    }

    function memPct() {
        if (memTotal === "" || memAvail === "") return "0%"
        let t = parseFloat(memTotal), a = parseFloat(memAvail)
        if (!t) return "0%"
        return Math.round(((t - a) / t) * 100) + "%"
    }
}
