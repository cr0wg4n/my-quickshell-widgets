import Quickshell.Io
import QtQuick
import "../common"

// CPU (outer), RAM (middle) and storage (inner) rings, plus CPU temperature.
GlassWindow {
    id: root
    cornerRadius: baseWidth / 2

    // Ring fractions are 0..1; sizes are GiB; temp is °C (NaN when no sensor).
    property real cpu: 0
    property real ram: 0
    property real disk: 0
    property real ramUsed: 0
    property real ramTotal: 0
    property real diskUsed: 0
    property real diskTotal: 0
    property real temp: NaN
    property var prevCpu: null // last /proc/stat sample, needed for the usage delta

    // One shell call per tick; output lines: cpu, MemTotal, MemAvailable, "used size" of the disk, temp (m°C).
    Process {
        id: probe
        // $1 is the mount to report; the sensor loop tries the best CPU sensors first.
        command: ["sh", "-c",
            "head -1 /proc/stat; grep -E '^Mem(Total|Available)' /proc/meminfo; " +
            "df -B1 --output=used,size \"$1\" | tail -1; " +
            "for n in k10temp coretemp zenpower cpu_thermal acpitz; do " +
            "f=$(grep -lx \"$n\" /sys/class/hwmon/*/name 2>/dev/null | head -1); " +
            "[ -n \"$f\" ] && { cat \"${f%name}temp1_input\"; break; }; done",
            "sh", Constants.diskPath]
        stdout: StdioCollector { onStreamFinished: root.parse(text) }
    }
    Timer {
        interval: Constants.statsIntervalMs; running: true; repeat: true; triggeredOnStart: true
        onTriggered: if (!probe.running) probe.running = true
    }

    function parse(output) {
        const lines = output.trim().split("\n")
        if (lines.length < 4) return

        const jiffies = lines[0].trim().split(/\s+/).slice(1, 9).map(Number)
        const idle = jiffies[3] + jiffies[4]
        const total = jiffies.reduce((a, b) => a + b, 0)
        if (prevCpu && total > prevCpu.total)
            cpu = 1 - (idle - prevCpu.idle) / (total - prevCpu.total)
        prevCpu = { idle: idle, total: total }

        const kibToGib = line => parseInt(line.split(/\s+/)[1]) / 1048576
        ramTotal = kibToGib(lines[1])
        ramUsed = ramTotal - kibToGib(lines[2])
        ram = ramUsed / ramTotal

        const [used, size] = lines[3].trim().split(/\s+/).map(bytes => Number(bytes) / 1073741824)
        diskUsed = used
        diskTotal = size
        disk = used / size

        temp = lines.length > 4 ? parseInt(lines[4]) / 1000 : NaN
    }

    Ring { value: root.cpu;  ringRadius: 104; tint: Theme.primary }
    Ring { value: root.ram;  ringRadius: 86;  tint: Theme.secondary }
    Ring { value: root.disk; ringRadius: 68;  tint: Theme.tertiary }

    Column {
        anchors.centerIn: parent
        spacing: 3
        Repeater {
            model: [
                { icon: "cpu", tint: Theme.primary, size: 17, text: Math.round(root.cpu * 100) + " %" },
                { icon: "thermometer", tint: Theme.primary, size: 12, text: isNaN(root.temp) ? "n/a" : Math.round(root.temp) + " °C" },
                { icon: "memory-stick", tint: Theme.secondary, size: 12, text: root.ramUsed.toFixed(1) + " / " + root.ramTotal.toFixed(0) + " GiB" },
                { icon: "hard-drive", tint: Theme.tertiary, size: 12, text: root.diskUsed.toFixed(0) + " / " + root.diskTotal.toFixed(0) + " GiB" }
            ]
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 6
                Icon { name: modelData.icon; tint: modelData.tint; size: modelData.size; anchors.verticalCenter: parent.verticalCenter }
                Text {
                    text: modelData.text
                    color: modelData.tint
                    font { family: Theme.font; pixelSize: modelData.size }
                }
            }
        }
    }
}
