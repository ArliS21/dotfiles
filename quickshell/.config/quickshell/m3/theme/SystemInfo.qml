import QtQuick

// Datos de sistema (CPU/RAM/disco/batería). El shell lanza los procesos
// y alimenta estas propiedades vía update().
QtObject {
    id: svc

    property real cpu: 0
    property real memPct: 0
    property string memUsed: ""
    property string memTotal: ""
    property real batPct: 50
    property bool batCharging: false
    property real diskPct: 0
    property bool charging: false

    readonly property string cpuLabel: Math.round(cpu) + "%"
    readonly property string memLabel: Math.round(memPct) + "%"
    readonly property string batLabel: Math.round(batPct) + "%"

    function setCpu(v) { cpu = v }
    function setMem(total, avail) {
        let t = parseFloat(total), a = parseFloat(avail)
        if (t && a) {
            memTotal = (t/1048576).toFixed(1) + " GB"
            memUsed = ((t-a)/1048576).toFixed(1) + " GB"
            memPct = ((t-a)/t)*100
        }
    }
    function setBat(c, status) {
        let v = parseFloat(c); if (!isNaN(v)) batPct = v
        batCharging = String(status).toLowerCase().includes("charg")
    }
    function setDisk(v) { let x = parseFloat(v); if (!isNaN(x)) diskPct = x }
}
