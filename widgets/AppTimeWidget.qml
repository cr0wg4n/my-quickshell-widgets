import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick
import "../common"

// Screen time per focused app today (top 5) and system uptime.
GlassWindow {
    id: root
    baseWidth: Constants.cardWidth
    baseHeight: list.implicitHeight + 32 // grows with the number of apps

    property string day: today()
    property string focused: ""   // window class in focus, "" when none
    property var seconds: ({})    // class -> seconds today
    property var ranking: []      // [class, seconds] pairs, top 5
    property real total: 0
    property real uptime: 0

    function today() { return Qt.formatDate(new Date(), "yyyy-MM-dd") }

    function formatDuration(s) {
        const h = Math.floor(s / 3600), m = Math.floor(s % 3600 / 60)
        if (s < 60) return "<1m"
        return h > 0 ? h + "h " + m + "m" : m + "m"
    }

    // Count one second for the focused app and rebuild the ranking.
    function tick() {
        if (today() !== day) { seconds = ({}); day = today() }
        if (focused && !idle.isIdle) {
            const counts = seconds
            counts[focused] = (counts[focused] || 0) + 1
            seconds = counts
        }
        const sorted = Object.entries(seconds).sort((a, b) => b[1] - a[1])
        total = sorted.reduce((sum, entry) => sum + entry[1], 0)
        ranking = sorted.slice(0, Constants.topAppsCount)
    }

    IdleMonitor { // pauses counting after Constants.idleTimeoutSec without input
        id: idle
        enabled: Constants.idleTimeoutSec > 0
        timeout: Constants.idleTimeoutSec
        respectInhibitors: false // video playback must not count as "active"
    }

    // --- sources -----------------------------------------------------------

    Connections { // focus changes; data is "class,title"
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "activewindow") root.focused = event.data.split(",")[0]
        }
    }

    Process { // initial focus, before the first event arrives
        command: ["hyprctl", "activewindow", "-j"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: try { root.focused = JSON.parse(text).class || "" } catch (e) {}
        }
    }

    Process {
        id: uptimeProbe
        command: ["sh", "-c", "cut -d' ' -f1 /proc/uptime"]
        stdout: StdioCollector { onStreamFinished: root.uptime = parseFloat(text) }
    }

    // --- persistence: one file per day so restarts keep the counts ----------

    FileView {
        id: store
        path: Constants.stateDir + "/quickshell-apptime-" + root.day + ".json"
        printErrors: false // absent on the first run of a day
        onLoaded: try { root.seconds = JSON.parse(text()) } catch (e) { console.log("bad apptime file: " + e) }
    }

    Timer { interval: Constants.appTimeTickMs; running: true; repeat: true; onTriggered: root.tick() }
    Timer {
        interval: Constants.appTimeSaveMs; running: true; repeat: true; triggeredOnStart: true
        onTriggered: {
            uptimeProbe.running = true
            if (root.total > 0) store.setText(JSON.stringify(root.seconds))
        }
    }

    // --- view ------------------------------------------------------------------

    Column {
        id: list
        anchors { top: parent.top; left: parent.left; right: parent.right; margins: 16 }
        spacing: 10

        Row { // header: uptime left, today's total right
            width: parent.width
            Row {
                width: parent.width / 2
                spacing: 6
                Icon { name: "power"; tint: Theme.tertiary; size: 14; anchors.verticalCenter: parent.verticalCenter }
                Text { text: root.formatDuration(root.uptime); color: Theme.tertiary; font { family: Theme.font; pixelSize: 14 } }
            }
            Row {
                width: parent.width / 2
                layoutDirection: Qt.RightToLeft
                spacing: 6
                Icon { name: "monitor"; tint: Theme.primary; size: 14; anchors.verticalCenter: parent.verticalCenter }
                Text { text: root.formatDuration(root.total); color: Theme.primary; font { family: Theme.font; pixelSize: 14 } }
            }
        }

        Repeater {
            model: root.ranking
            Item {
                width: parent.width; height: 28

                Rectangle { // bar, scaled to the top app
                    width: parent.width * modelData[1] / root.ranking[0][1]; height: parent.height
                    radius: 8
                    color: Theme.primary; opacity: 0.25
                    Behavior on width { NumberAnimation { duration: 400 } }
                }
                Text { // "org.kde.dolphin" -> "dolphin"
                    x: 8; anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 60; elide: Text.ElideRight
                    text: modelData[0].split(".").pop()
                    color: Theme.on_surface_variant
                    font { family: Theme.font; pixelSize: 13 }
                }
                Text {
                    anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    text: root.formatDuration(modelData[1])
                    color: Theme.secondary
                    font { family: Theme.font; pixelSize: 13 }
                }
            }
        }
    }
}
