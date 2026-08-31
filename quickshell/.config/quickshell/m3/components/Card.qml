import QtQuick
import QtQuick.Effects
import "../theme"

// Tarjeta MD3 (surface translúcida, radios grandes, sombra suave).
Rectangle {
    id: root

    property color cardColor: Appearance.surface_container_low
    property color borderColor: Appearance.outline_variant
    property int cardRadius: Appearance.radiusCard
    property real cardOpacity: 0.88
    property color shadowColor: Qt.rgba(0, 0, 0, 0.35)

    color: Qt.alpha(cardColor, cardOpacity)
    radius: cardRadius
    border.width: 1
    border.color: Qt.alpha(borderColor, 0.35)

    Behavior on color { ColorAnimation { duration: 240 } }
    Behavior on radius { NumberAnimation { duration: 240 } }

    layer.enabled: true
    layer.effect: MultiEffect {
        shadowEnabled: true
        shadowColor: root.shadowColor
        shadowBlur: 0.45
        shadowVerticalOffset: 5
        shadowHorizontalOffset: 0
        autoPaddingEnabled: true
    }
}
