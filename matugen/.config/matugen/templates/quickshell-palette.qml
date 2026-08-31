pragma Singleton
import QtQuick

QtObject {
	<* for name, value in colors *>
		readonly property color {{name}}: "{{value.default.hex}}"
	<* endfor *>
	// Derived semantic tokens
	property color surfaceGlass: Qt.alpha(surface_container_low, 0.82)
	property color surfaceGlassHeavy: Qt.alpha(surface_container, 0.92)
	property int pxSmall: 12
	property int pxNormal: 14
	property int pxMedium: 18
	property int pxLarge: 30
	property int pxHuge: 64
	property int radiusCard: 24
	property int radiusButton: 16
	property real barHeight: 46
	property real cardPadding: 18
	property real gap: 12
}
