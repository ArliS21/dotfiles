import QtQuick

// Calendario Material 3. Colores inyectados por el padre.
Rectangle {
    id: root

    property color bgColor: "#241a23"
    property color borderColor: "#4b3f4a"
    property color fg: "#ece0ea"
    property color fgDim: "#cfc2cf"
    property color accent: "#ddb7d8"
    property color accentText: "#3d243d"

    readonly property var now: new Date()
    readonly property int dayOfMonth: now.getDate()
    readonly property int daysInMonth: new Date(now.getFullYear(), now.getMonth() + 1, 0).getDate()
    readonly property int firstWeekday: new Date(now.getFullYear(), now.getMonth(), 1).getDay()

    implicitWidth: 300
    implicitHeight: 190

    color: Qt.alpha(bgColor, 0.92)
    radius: 24
    border.width: 1
    border.color: Qt.alpha(borderColor, 0.32)

    Column {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 14

        Text {
            text: Qt.formatDate(now, "MMMM yyyy")
            color: root.fg
            font.pixelSize: 17
            font.weight: Font.Bold
        }

        Grid {
            width: parent.width
            columns: 7
            rowSpacing: 6
            columnSpacing: 6
            Repeater {
                model: 35
                delegate: Rectangle {
                    width: parent.width / 7 - 7
                    height: 22
                    radius: 6
                    color: root.isToday(index) ? root.accent : "transparent"
                    Text {
                        anchors.centerIn: parent
                        text: root.dayNum(index)
                        color: root.isToday(index) ? root.accentText : root.fgDim
                        font.pixelSize: 12
                        font.bold: root.isToday(index)
                    }
                }
            }
        }
    }

    function isToday(i) {
        return dayNum(i) === dayOfMonth
    }
    function dayNum(i) {
        let n = i - firstWeekday + 1
        return n > 0 && n <= daysInMonth ? n : ""
    }
}
