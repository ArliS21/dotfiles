import QtQuick
import "../theme"

// Tarjeta de calendario mensual MD3 (día actual resaltado).
Card {
    id: root

    implicitWidth: 230
    implicitHeight: contentColumn.implicitHeight + Appearance.cardPadding * 2

    Column {
        id: contentColumn
        anchors.fill: parent
        anchors.margins: Appearance.cardPadding
        spacing: 12

        Text {
            text: TimeService.monthYear
            color: Appearance.on_surface
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 16
            font.weight: Font.Bold
        }

        // Encabezado de días
        Row {
            spacing: grid.spacing
            Repeater {
                model: ["L", "M", "X", "J", "V", "S", "D"]
                delegate: Text {
                    required property string modelData
                    width: root.cellWidth()
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    color: Appearance.outline
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 11
                }
            }
        }

        Grid {
            id: grid
            columns: 7
            spacing: 6
            Repeater {
                model: 42
                delegate: Rectangle {
                    readonly property int cell: root.dayAt(index)
                    width: root.cellWidth()
                    height: 26
                    radius: 8
                    color: cell === TimeService.day ? Appearance.primary : "transparent"
                    Text {
                        anchors.centerIn: parent
                        text: cell ? cell : ""
                        color: cell === TimeService.day ? Appearance.on_primary
                              : (cell ? Appearance.on_surface : "transparent")
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 12
                        font.weight: cell === TimeService.day ? Font.Bold : Font.Normal
                    }
                }
            }
        }
    }

    function cellWidth() { return (width - Appearance.cardPadding * 2 - 6 * 6) / 7 }
    function dayAt(i) {
        // día 1 empieza en firstWeekday (lunes=0). 42 celdas cubren el mes.
        var first = new Date(TimeService.year, TimeService.month - 1, 1).getDay()
        var mondayFirst = (first + 6) % 7
        var dayNum = i - mondayFirst + 1
        var dim = new Date(TimeService.year, TimeService.month, 0).getDate()
        return dayNum > 0 && dayNum <= dim ? dayNum : 0
    }
}
