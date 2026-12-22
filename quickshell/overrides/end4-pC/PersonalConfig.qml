import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.modules.common
import qs.modules.common.widgets

ContentPage {
    id: page
    forceWidth: true
    baseWidth: Math.max(0, Math.min(720, width - 32))
    bottomContentPadding: 20

    property var settings: ({})
    property string feedback: ""
    property bool failed: false

    function run(action, value) {
        if (settingsProcess.running)
            return
        page.feedback = ""
        page.failed = false
        const args = ["python3", Qt.resolvedUrl("../../../../scripts/personal-settings.py").toString().replace(/^file:\/\//, ""), action]
        if (value !== undefined)
            args.push(String(value))
        settingsProcess.command = args
        settingsProcess.running = true
    }

    function shortcut(value) {
        return value.replace(/Shift_L/g, "Mayús izq.").replace(/Shift_R/g, "Mayús der.").replace(/\+/g, " + ")
    }

    function applyFps() {
        if (applyButton.enabled)
            page.run("fps", fpsField.text.trim())
    }

    function addFps(limit) {
        const draft = fpsField.text.trim().replace(/,\s*$/, "")
        const alreadyAdded = draft.split(",").some(value => {
            const entry = value.trim()
            return entry !== "" && Number(entry) === limit
        })
        if (!alreadyAdded)
            fpsField.text = draft === "" ? String(limit) : draft + ", " + limit
    }

    onVisibleChanged: {
        if (visible)
            Qt.callLater(() => page.run("read"))
    }

    Process {
        id: settingsProcess
        stdout: StdioCollector { id: result }
        stderr: StdioCollector { id: errors }
        onExited: exitCode => {
            if (exitCode !== 0) {
                page.failed = true
                page.feedback = errors.text.trim() || "No se pudo guardar el ajuste."
                return
            }
            try {
                page.settings = JSON.parse(result.text)
                if (command[2] === "read" || command[2] === "fps")
                    fpsField.text = page.settings.fpsLimits ?? ""
                if (command[2] !== "read")
                    page.feedback = "Ajuste guardado."
            } catch (error) {
                page.failed = true
                page.feedback = "No se pudo leer la configuración."
            }
        }
    }

    component Hint: StyledText {
        Layout.fillWidth: true
        wrapMode: Text.WordWrap
        color: Appearance.colors.colSubtext
        font.pixelSize: Appearance.font.pixelSize.small
    }

    ContentSection {
        title: "Pantalla"
        icon: "monitor"

        GroupedList {
            ColumnLayout {
                spacing: 10

                StyledText {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    text: "Apagar la pantalla por inactividad"
                }

                ConfigSelectionArray {
                    Layout.fillWidth: true
                    Layout.leftMargin: 0
                    Layout.rightMargin: 0
                    enabled: page.settings.displaySeconds !== undefined && !settingsProcess.running
                    currentValue: page.settings.displaySeconds ?? -1
                    onSelected: seconds => {
                        if (seconds !== currentValue)
                            page.run("display", seconds)
                    }
                    options: [
                        { displayName: "5 min", value: 300 },
                        { displayName: "10 min", value: 600 },
                        { displayName: "15 min", value: 900 },
                        { displayName: "20 min", value: 1200 },
                        { displayName: "30 min", value: 1800 },
                        { displayName: "1 h", value: 3600 },
                        { displayName: "Nunca", value: 0 }
                    ]
                }

                Hint {
                    visible: text.length > 0
                    text: {
                        const seconds = page.settings.displaySeconds
                        if (page.settings.displayError)
                            return page.settings.displayError
                        if (seconds !== undefined && ![0, 300, 600, 900, 1200, 1800, 3600].includes(seconds))
                            return "Tiempo actual: %1 s".arg(seconds)
                        return ""
                    }
                }
            }
        }
    }

    ContentSection {
        title: "Juegos · MangoHud"
        icon: "sports_esports"

        GroupedList {
            ColumnLayout {
                spacing: 4

                RowLayout {
                    Layout.fillWidth: true

                    StyledText {
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        text: "Mostrar estadísticas al iniciar el juego"
                    }

                    StyledSwitch {
                        Accessible.name: "Mostrar estadísticas al iniciar el juego"
                        enabled: page.settings.hudVisible !== undefined && !settingsProcess.running
                        checked: page.settings.hudVisible ?? false
                        checkable: false
                        onClicked: page.run("hud", page.settings.hudVisible ? "0" : "1")
                    }
                }

                Hint {
                    text: page.settings.hudShortcut
                        ? "Pulsa %1 dentro del juego para mostrar u ocultar las estadísticas.".arg(page.shortcut(page.settings.hudShortcut))
                        : (page.settings.hudError ?? "")
                    visible: text.length > 0
                }
            }

            ColumnLayout {
                spacing: 6

                StyledText { text: "Límites de FPS" }

                StyledComboBox {
                    Accessible.name: "Añadir límite de FPS"
                    enabled: fpsField.enabled
                    displayText: "Añadir límite de FPS"
                    textRole: "label"
                    valueRole: "limit"
                    currentIndex: -1
                    model: [
                        { label: "Sin límite", limit: 0 },
                        { label: "30 FPS", limit: 30 },
                        { label: "60 FPS", limit: 60 },
                        { label: "90 FPS", limit: 90 },
                        { label: "120 FPS", limit: 120 },
                        { label: "144 FPS", limit: 144 },
                        { label: "160 FPS", limit: 160 },
                        { label: "165 FPS", limit: 165 },
                        { label: "200 FPS", limit: 200 }
                    ]
                    onActivated: index => {
                        page.addFps(valueAt(index))
                        currentIndex = -1
                    }
                }

                RowLayout {
                    Layout.fillWidth: true

                    MaterialTextField {
                        id: fpsField
                        Accessible.name: "Límites de FPS"
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        enabled: page.settings.fpsLimits !== undefined && !settingsProcess.running
                        onAccepted: page.applyFps()
                    }

                    DialogButton {
                        id: applyButton
                        buttonText: "Guardar"
                        enabled: fpsField.enabled && fpsField.text.trim() !== ""
                            && fpsField.text.replace(/\s/g, "") !== page.settings.fpsLimits.replace(/\s/g, "")
                        onClicked: page.applyFps()
                    }
                }

                Hint {
                    text: page.settings.fpsShortcut
                        ? "Separa los valores con comas. Usa 0 para jugar sin límite. Pulsa %1 para alternarlos dentro del juego.".arg(page.shortcut(page.settings.fpsShortcut))
                        : ""
                    visible: text.length > 0
                }

                Hint {
                    text: "Si el juego ya está abierto, vuelve a abrirlo para aplicar los cambios."
                }
            }
        }
    }

    Hint {
        visible: text.length > 0
        text: settingsProcess.running ? (settingsProcess.command[2] === "read" ? "Cargando ajustes…" : "Guardando ajuste…") : page.feedback
        color: page.failed ? Appearance.m3colors.m3error : Appearance.colors.colSubtext
    }
}
