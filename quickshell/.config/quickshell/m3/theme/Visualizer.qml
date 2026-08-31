import QtQuick

// Visualizador de audio (datos). El shell lanza cava y alimenta intensity.
QtObject {
    id: svc

    readonly property int bars: 20
    property bool active: false
    property real intensity: 0
    property var points: []

    function setIntensity(v) {
        intensity = Math.max(0, Math.min(1, v / 2000))
        active = intensity > 0.01
        points = generate(new Array(bars))
    }
    function generate(points) {
        var half = (bars - 1) / 2
        for (let i = 0; i < bars; i++) {
            var centered = Math.abs(i - half) / half
            var base = intensity * (1 - centered * 0.72)
            var wave = (Math.sin((i * 0.6) + (intensity * 10)) + 1) / 2
            points[i] = Math.max(0.02, Math.min(1, base * (0.7 + 0.3 * wave)))
        }
        return points
    }
}
