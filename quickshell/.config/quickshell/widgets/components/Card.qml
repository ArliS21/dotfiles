import QtQuick

// Tarjeta Material 3 reutilizable. Colores inyectados por el padre.
Rectangle {
    id: root

    property color cardColor: "#241a23"
    property color borderColor: "#4b3f4a"
    property int cardRadius: 24
    property real cardOpacity: 0.92

    width: 260
    color: Qt.alpha(cardColor, cardOpacity)
    radius: cardRadius
    border.width: 1
    border.color: Qt.alpha(borderColor, 0.32)
    Behavior on color { ColorAnimation { duration: 220 } }
}
