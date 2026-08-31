import QtQuick
import "../theme"

// Reloj-flor MD3 (círculo con muescas y manecillas), como en las capturas.
Item {
    id: root

    property int numMarks: 12
    property real ringRadius: Math.min(width, height) / 2 - 8

    implicitWidth: 190
    implicitHeight: 190

    // manecillas basadas en la hora actual
    readonly property var now: TimeService.now
    readonly property real hourAngle: ((now.getHours() % 12) + now.getMinutes() / 60) / 12 * 360
    readonly property real minAngle: (now.getMinutes() + now.getSeconds() / 60) / 60 * 360
    readonly property real secAngle: now.getSeconds() / 60 * 360

    Canvas {
        anchors.fill: parent
        onPaint: {
            var ctx = getContext("2d")
            var cx = width / 2
            var cy = height / 2
            var r = root.ringRadius
            ctx.reset()

            // anillo exterior con muescas
            ctx.fillStyle = Qt.alpha(Appearance.primary, 0.92)
            ctx.beginPath()
            ctx.arc(cx, cy, r, 0, Math.PI * 2)
            ctx.fill()

            // muescas oscuras alrededor
            for (var i = 0; i < root.numMarks; i++) {
                var ang = (i / root.numMarks) * Math.PI * 2 - Math.PI / 2
                var x1 = cx + Math.cos(ang) * (r - 6)
                var y1 = cy + Math.sin(ang) * (r - 6)
                var x2 = cx + Math.cos(ang) * (r)
                var y2 = cy + Math.sin(ang) * (r)
                ctx.strokeStyle = Qt.alpha(Appearance.on_primary, 0.55)
                ctx.lineWidth = 3
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(x1, y1)
                ctx.lineTo(x2, y2)
                ctx.stroke()
            }

            // horas / minutos
            function hand(angle, len, width, color) {
                var a = (angle - 90) * Math.PI / 180
                ctx.strokeStyle = color
                ctx.lineWidth = width
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(cx, cy)
                ctx.lineTo(cx + Math.cos(a) * len, cy + Math.sin(a) * len)
                ctx.stroke()
            }

            hand(root.hourAngle, r * 0.5, 7, Appearance.on_primary)
            hand(root.minAngle, r * 0.72, 5, Appearance.on_primary)
            hand(root.secAngle, r * 0.62, 2, Qt.alpha(Appearance.on_primary, 0.6))

            // centro
            ctx.fillStyle = Appearance.on_primary
            ctx.beginPath()
            ctx.arc(cx, cy, 6, 0, Math.PI * 2)
            ctx.fill()
        }
    }
}
