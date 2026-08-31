import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import "theme"
import "Bar.qml"
import "components/"

// ────────────────────────────────────────────────────────────────
//  Shell M3 · barra elegante + widgets de escritorio
//  Colores: Appearance (generado por matugen desde el wallpaper).
// ────────────────────────────────────────────────────────────────
ShellRoot {
    id: root

    // ── Servicios (datos) ──
    readonly property SystemInfo sys: SystemInfo {}
    readonly property Weather weather: Weather {}
    readonly property MprisController media: MprisController {}
    readonly property Visualizer viz: Visualizer {}

    // Pantalla principal: la más grande (área). Se fija aquí para que la
    // esquina inferior-izquierda de los widgets no dependa del cursor.
    readonly property var widgetScreen: {
        let best = null
        for (const s of Quickshell.screens) {
            if (!best || s.width * s.height > best.width * best.height) best = s
        }
        return best ?? null
    }

    // ── Reloj: Timer central → TimeService.tick() ──
    Timer { interval: 1000; running: true; repeat: true; onTriggered: TimeService.tick() }

    // ── Sistema: procesos en un host oculto ──
    Item {
        id: sysHost
        visible: false
        property string memBuf: ""
        property string batBuf: ""
        Process { id: cpuProc; command: ["bash","-c","top -bn1 | grep '%Cpu' | tr -d ' ' | awk -F: '{print $2}' | awk -F, '{print $1}'"]
            stdout: SplitParser { onRead: d => { let v = parseFloat(d.trim()); if (!isNaN(v)) root.sys.setCpu(v) } } }
        Process { id: memProc; command: ["bash","-c","grep MemTotal /proc/meminfo | awk '{print $2}'; grep MemAvailable /proc/meminfo | awk '{print $2}'"]
            stdout: SplitParser { onRead: d => {
                sysHost.memBuf += (sysHost.memBuf ? "\n" : "") + d.trim()
                let l = sysHost.memBuf.split("\n")
                if (l.length >= 2) { root.sys.setMem(l[0], l[1]); sysHost.memBuf = "" }
            } } }
        Process { id: batProc; command: ["bash","-c","cat /sys/class/power_supply/BAT0/capacity 2>/dev/null; cat /sys/class/power_supply/BAT0/status 2>/dev/null"]
            stdout: SplitParser { onRead: d => {
                sysHost.batBuf += (sysHost.batBuf ? "\n" : "") + d.trim()
                let l = sysHost.batBuf.split("\n")
                if (l.length >= 2) { root.sys.setBat(l[0], l[1]); sysHost.batBuf = "" }
            } } }
        Process { id: diskProc; command: ["bash","-c","df -h / | awk 'NR==2 {print $5}' | tr -d '%'"]
            stdout: SplitParser { onRead: d => { let v = parseFloat(d.trim()); if (!isNaN(v)) root.sys.setDisk(v) } } }
    }

    // ── Clima ──
    Item {
        id: wxHost
        visible: false
        property string geoBuf: ""
        property string wxBuf: ""
        Process { id: geoProc; command: ["bash","-c","curl -s --max-time 8 https://ipwho.is/"]
            stdout: SplitParser { onRead: d => {
                wxHost.geoBuf += d.trim()
                try { let j = JSON.parse(wxHost.geoBuf)
                    if (j.success) {
                        root.weather.setGeo(j.latitude, j.longitude, j.city + ", " + (j.country_code||""))
                        weatherProc.command = ["bash","-c",
                            "curl -s --max-time 10 'https://api.open-meteo.com/v1/forecast?latitude=" + j.latitude + "&longitude=" + j.longitude +
                            "&current=temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m'"]
                        weatherProc.running = true
                        wxHost.geoBuf = ""
                    }
                } catch(e) {}
            } } }
        Process { id: weatherProc; command: []
            stdout: SplitParser { onRead: d => {
                wxHost.wxBuf += d.trim()
                try { let j = JSON.parse(wxHost.wxBuf); let c = j.current
                    if (c) {
                        root.weather.setCurrent(c.temperature_2m, c.relative_humidity_2m, c.wind_speed_10m, c.weather_code)
                        wxHost.wxBuf = ""
                    }
                } catch(e) {}
            } } }
    }

    // ── Visualizador (cava) ──
    Item {
        visible: false
        Process { id: vizProc; command: ["python3","/home/walo/.config/quickshell/m3/services/visualizer-bridge.py","/home/walo/.config/cava/config"]
            running: true
            stdout: SplitParser { onRead: d => { let v = parseFloat(d.trim()); if (!isNaN(v)) root.viz.setIntensity(v) } } }
    }

    // ── Timers: actualizan sistema y clima ──
    Timer { interval: 3000; running: true; repeat: true;
        onTriggered: { cpuProc.running = true; memProc.running = true; batProc.running = true; diskProc.running = true } }
    Timer { interval: 600000; running: true; repeat: true; onTriggered: geoProc.running = true }

    Component.onCompleted: {
        cpuProc.running = true; memProc.running = true; batProc.running = true; diskProc.running = true
        geoProc.running = true
        TimeService.tick()
    }

    // ── Dock inferior (estilo end4-pC) ──
    Bar {
        sys: root.sys
        media: root.media
        viz: root.viz
        widgetScreen: root.widgetScreen
    }

    // ── Widgets de escritorio (esquina superior-izquierda) ──
    // GridLayout con celdas de tamaño definido: la ventana se ajusta al
    // contenido real (grid.implicitWidth/Height), así nunca se recorta y
    // queda responsive al layout.
    PanelWindow {
        id: wpanel
        anchors { top: true; left: true }
        width: grid.implicitWidth + 48
        height: grid.implicitHeight + 48
        color: "transparent"
        screen: root.widgetScreen

        Item {
            anchors.fill: parent
            anchors.margins: 24

            GridLayout {
                id: grid
                anchors.fill: parent
                columns: 3
                rowSpacing: 14
                columnSpacing: 14

                // ── Fila 0: reloj analogico + reloj digital + clima ──
                ClockFlower { Layout.row: 0; Layout.column: 0; implicitWidth: 168; implicitHeight: 168 }

                BigClock {
                    Layout.row: 0; Layout.column: 1
                    Layout.fillWidth: true; Layout.fillHeight: true
                }

                WeatherCard {
                    Layout.row: 0; Layout.column: 2
                    Layout.fillWidth: true; Layout.fillHeight: true
                    weather: root.weather
                }

                // ── Fila 1: recursos + calendario + reproductor ──
                Resources {
                    Layout.row: 1; Layout.column: 0
                    Layout.fillWidth: true; Layout.fillHeight: true
                    sys: root.sys
                }

                CalendarCard {
                    Layout.row: 1; Layout.column: 1
                    Layout.fillWidth: true; Layout.fillHeight: true
                }

                Column {
                    Layout.row: 1; Layout.column: 2
                    Layout.fillWidth: true; Layout.fillHeight: true
                    spacing: 14
                    MediaCard { media: root.media; Layout.fillWidth: true }
                    MediaLyrics { media: root.media; Layout.fillWidth: true }
                }
            }
        }
    }
}
