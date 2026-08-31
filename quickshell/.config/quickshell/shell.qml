import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick

PanelWindow {
    id: root

    implicitWidth: 380
    implicitHeight: 520

    color: "transparent"

    anchors {
        top: true
        right: true
    }

    property string wifiOutput: ""
    property bool loading: false

    ListModel {
        id: networksModel
    }

    function refresh() {
        networksModel.clear()
        wifiOutput = ""
        loading = true
        wifiProcess.running = true
    }

    function loadNetworks() {

        networksModel.clear()

        try {

            let data = JSON.parse(
                wifiOutput.trim()
            )

            for (let network of data) {

                networksModel.append({
                    name: network.name,
                    connected: network.connected,
                    security: network.security,
                    signal: network.signal
                })
            }

            console.log(
                "Redes encontradas:",
                networksModel.count
            )

        } catch (e) {

            console.log(
                "ERROR JSON:",
                e
            )

            console.log(
                "DATOS:",
                wifiOutput
            )
        }

        loading = false
    }

    Process {
        id: wifiProcess

        command: [
            "python",
            "/home/walo/.config/quickshell/wifi.py"
        ]

        stdout: SplitParser {

            onRead: data => {
                wifiOutput += data
            }
        }

        onExited: {
            root.loadNetworks()
        }
    }

    Component.onCompleted: {
        refresh()
    }

    Rectangle {

        anchors.fill: parent

        color: "#141820"

        radius: 14

        border.width: 1
        border.color: "#2a3240"

        Column {

            anchors.fill: parent
            anchors.margins: 16

            spacing: 10

            Row {

                width: parent.width
                height: 34

                Text {
                    text: "󰤨"

                    color: "#8be9fd"

                    font.pixelSize: 21

                    anchors.verticalCenter:
                        parent.verticalCenter
                }

                Text {
                    text: "Wi-Fi"

                    color: "#d8dee9"

                    font.pixelSize: 20
                    font.bold: true

                    anchors.verticalCenter:
                        parent.verticalCenter

                    leftPadding: 8
                }

                Item {
                    width: parent.width - 160
                    height: 1
                }

                Text {

                    text: loading
                        ? "󰑓"
                        : "󰑐"

                    color: loading
                        ? "#8be9fd"
                        : "#7f8a9a"

                    font.pixelSize: 18

                    anchors.verticalCenter:
                        parent.verticalCenter

                    MouseArea {

                        anchors.fill: parent

                        cursorShape:
                            Qt.PointingHandCursor

                        onClicked: {

                            if (!loading)
                                root.refresh()
                        }
                    }
                }
            }

            Text {

                text: loading
                    ? "Buscando redes..."
                    : "Redes disponibles"

                color: "#7f8a9a"

                font.pixelSize: 12
            }

            Text {

                visible:
                    !loading &&
                    networksModel.count === 0

                text: "No se encontraron redes"

                color: "#7f8a9a"

                font.pixelSize: 13
            }

            Repeater {

                model: networksModel

                delegate: Rectangle {

                    width: 348
                    height: 58

                    radius: 10

                    color:
                        mouse.containsMouse
                        ? "#252d3a"
                        : "#1b212c"

                    MouseArea {

                        id: mouse

                        anchors.fill: parent

                        hoverEnabled: true
                    }

                    Row {

                        anchors.fill: parent

                        anchors.leftMargin: 14
                        anchors.rightMargin: 14

                        spacing: 12

                        Text {

                            anchors.verticalCenter:
                                parent.verticalCenter

                            text: {

                                if (model.signal >= -50)
                                    return "󰤨"

                                if (model.signal >= -60)
                                    return "󰤥"

                                if (model.signal >= -70)
                                    return "󰤢"

                                if (model.signal >= -80)
                                    return "󰤟"

                                return "󰤯"
                            }

                            color:
                                model.connected
                                ? "#8be9fd"
                                : "#aab4c3"

                            font.pixelSize: 21
                        }

                        Column {

                            anchors.verticalCenter:
                                parent.verticalCenter

                            width: 225

                            spacing: 2

                            Text {

                                text: model.name

                                color: "#d8dee9"

                                font.pixelSize: 14

                                font.weight:
                                    Font.Medium

                                width: parent.width

                                elide:
                                    Text.ElideRight
                            }

                            Text {

                                text:
                                    model.connected
                                    ? "Conectado  •  "
                                      + model.signal
                                      + " dBm"
                                    : model.signal
                                      + " dBm"

                                color:
                                    model.connected
                                    ? "#8be9fd"
                                    : "#7f8a9a"

                                font.pixelSize: 11
                            }
                        }

                        Text {

                            anchors.verticalCenter:
                                parent.verticalCenter

                            text:
                                model.security === "psk"
                                ? "󰌾"
                                : ""

                            color: "#7f8a9a"

                            font.pixelSize: 16
                        }
                    }
                }
            }
        }
    }
}
