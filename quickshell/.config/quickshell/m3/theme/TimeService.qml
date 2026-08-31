pragma Singleton
import QtQuick

// Reloj (singleton). El shell llama tick() desde un Timer para actualizar.
QtObject {
    id: svc

    property var now: new Date()

    readonly property string time: Qt.formatTime(now, "HH:mm")
    readonly property string hours: Qt.formatTime(now, "hh")
    readonly property string minutes: Qt.formatTime(now, "mm")
    readonly property string seconds: Qt.formatTime(now, "ss")
    readonly property string ampm: Qt.formatTime(now, "AP")
    readonly property string longDate: Qt.formatDate(now, "dddd, d 'de' MMMM")
    readonly property string shortDate: Qt.formatDate(now, "d MMM")
    readonly property string monthYear: Qt.formatDate(now, "MMMM yyyy")
    readonly property int day: now.getDate()
    readonly property int month: now.getMonth() + 1
    readonly property int year: now.getFullYear()

    function tick() { now = new Date() }
    function split() { return time.split(/[: ]/) }
}
