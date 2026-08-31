import QtQuick
import QtQuick.Layouts
import "../theme"

// Barras del visualizador (usa los puntos de Visualizer).
Row {
    id: root

    property var viz
    property int barCount: Appearance ? 20 : 20
    property real dotSize: 3
    property real dotSpacing: 3
    property real maxBarHeight: 24

    spacing: dotSpacing
    height: maxBarHeight

    Repeater {
        model: root.barCount
        Rectangle {
            required property int index
            readonly property real v: root.viz
                ? (root.viz.intensity > 0 ? (root.viz.points[index] ?? 0) : 0)
                : 0
            width: root.dotSize
            height: Math.max(root.dotSize, v * root.maxBarHeight)
            radius: width / 2
            anchors.verticalCenter: parent.verticalCenter
            color: Appearance.primary
            opacity: root.viz && root.viz.intensity > 0 ? 0.9 : 0.25
            Behavior on height { NumberAnimation { duration: 90; easing.type: Easing.OutQuad } }
            Behavior on opacity { NumberAnimation { duration: 250 } }
        }
    }
}
