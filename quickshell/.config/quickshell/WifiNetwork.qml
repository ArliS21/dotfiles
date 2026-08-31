import QtQuick
import Quickshell
import Quickshell.Io

Rectangle {
    id: root

    property string networkPath: ""
    property string networkName: ""
    property string networkType: "open"
    property int signal: -100
    property bool connected: false

    width: parent.width
    height: 54

    radius: 10
    color: mouse.containsMouse
           ? "#252d3a"
           : (connected ? "#202a35" : "#1b212c")

    border.width: connected ? 1 : 0
    border.color: "#8be9fd"

    function signalIcon() {
        if (signal >= -50)
            return "󰤨"
        if (signal >= -60)
            return "󰤥"
        if (signal >= -70)
            return "󰤢"
        if (signal >= -80)
            return "󰤟"

        return "󰤯"
    }

    function connect() {
        connectProcess.running = true
    }

    Process {
        id: connectProcess

        command: [
            "busctl",
            "call",
            "net.connman.iwd",
            root.networkPath,
            "net.connman.iwd.Network",
            "Connect"
        ]
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true

        onClicked: root.connect()
    }

    Row {
        anchors.fill: parent
        anchors.leftMargin: 14
        anchors.rightMargin: 14

        spacing: 12

        Text {
            anchors.verticalCenter: parent.verticalCenter

            text: root.signalIcon()

            color: root.connected
                   ? "#8be9fd"
                   : "#aab4c3"

            font.pixelSize: 20
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter

            width: parent.width - 90

            spacing: 2

            Text {
                text: root.networkName

                color: "#d8dee9"

                font.pixelSize: 14
                font.weight: Font.Medium

                elide: Text.ElideRight

                width: parent.width
            }

            Text {
                text: root.signal + " dBm"

                color: "#7f8a9a"

                font.pixelSize: 11
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter

            text: root.connected
                  ? "󰄬"
                  : (root.networkType !== "open" ? "󰌾" : "")

            color: root.connected
                   ? "#8be9fd"
                   : "#7f8a9a"

            font.pixelSize: 16
        }
    }
}
