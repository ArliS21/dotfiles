pragma Singleton

import qs.modules.common
import QtQuick
import Quickshell
import Quickshell.Io

/** AMD GPU load and VRAM usage read from the kernel's amdgpu sysfs interface. */
Singleton {
    id: root

    property bool available: false
    property real usage: 0
    property real vramUsed: 0
    property real vramTotal: 1
    readonly property real vramUsedPercentage: vramTotal > 0 ? vramUsed / vramTotal : 0

    function bytesToGiBString(bytes) {
        return (bytes / (1024 * 1024 * 1024)).toFixed(1) + " GB"
    }

    Process {
        id: gpuProc
        running: true
        command: ["bash", "-c", "for d in /sys/class/drm/card*/device; do vendor=$(cat \"$d/vendor\" 2>/dev/null); if [ \"$vendor\" = 0x1002 ] && [ -r \"$d/gpu_busy_percent\" ] && [ -r \"$d/mem_info_vram_used\" ] && [ -r \"$d/mem_info_vram_total\" ]; then printf '%s %s %s\\n' \"$(cat \"$d/gpu_busy_percent\")\" \"$(cat \"$d/mem_info_vram_used\")\" \"$(cat \"$d/mem_info_vram_total\")\"; break; fi; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.trim().split(/\s+/).map(Number)
                if (parts.length === 3 && parts.every(Number.isFinite)) {
                    root.usage = Math.max(0, Math.min(1, parts[0] / 100))
                    root.vramUsed = parts[1]
                    root.vramTotal = Math.max(1, parts[2])
                    root.available = true
                } else {
                    root.available = false
                }
            }
        }
    }

    Timer {
        interval: Config?.options.resources.updateInterval ?? 3000
        running: true
        repeat: true
        onTriggered: {
            gpuProc.running = false
            gpuProc.running = true
        }
    }
}
