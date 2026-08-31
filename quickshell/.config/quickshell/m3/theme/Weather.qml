import QtQuick

// Clima (datos). El shell lanza los procesos y alimenta estas propiedades.
QtObject {
    id: svc

    property string city: "—"
    property real temp: 0
    property real wind: 0
    property real humidity: 0
    property bool loading: true
    property string condition: "…"
    property string conditionIcon: ""

    property real lat: 0
    property real lon: 0
    property bool geoDone: false

    function setGeo(lat, lon, city) {
        svc.lat = lat; svc.lon = lon; svc.city = city; svc.geoDone = true
    }
    function setCurrent(temp, humidity, wind, code) {
        svc.temp = Math.round(temp)
        svc.humidity = Math.round(humidity)
        svc.wind = Math.round(wind)
        svc.condition = codeName(code)
        svc.conditionIcon = codeIcon(code)
        loading = false
    }
    function codeName(code) {
        if (code === 0) return "Despejado"
        if (code === 1 || code === 2) return "Poco nublado"
        if (code === 3) return "Nublado"
        if (code === 45 || code === 48) return "Niebla"
        if (code >= 51 && code <= 67) return "Lluvia"
        if (code >= 71 && code <= 77) return "Nieve"
        if (code >= 80 && code <= 82) return "Chubascos"
        if (code >= 95) return "Tormenta"
        return "—"
    }
    function codeIcon(code) {
        if (code === 0) return ""
        if (code === 1 || code === 2) return ""
        if (code === 3) return ""
        if (code === 45 || code === 48) return ""
        if (code >= 51 && code <= 82) return ""
        if (code >= 95) return ""
        return ""
    }
}
