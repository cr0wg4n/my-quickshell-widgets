import Quickshell
import QtQuick
import "../common"

// Alternative clock (not loaded by shell.qml): the day as 96 squares, one per 15 minutes.
// Squares for elapsed time fade out, like a GitHub contributions graph emptying.
GlassWindow {
    implicitWidth: 210
    implicitHeight: 220

    SystemClock { id: clock; precision: SystemClock.Minutes }

    readonly property int block: Math.floor((clock.date.getHours() * 60 + clock.date.getMinutes()) / 15)

    Column {
        anchors.centerIn: parent
        spacing: 10

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clock.date, "HH:mm")
            color: Theme.primary
            font { family: Theme.font; pixelSize: 40 }
        }

        Grid { // filled column by column
            rows: 8
            flow: Grid.TopToBottom
            spacing: 3
            Repeater {
                model: 96
                Rectangle {
                    width: 12; height: 12; radius: 3
                    color: index === block ? Theme.tertiary : Theme.primary
                    opacity: index < block ? 0 : 1
                    Behavior on opacity { NumberAnimation { duration: 600 } }
                }
            }
        }
    }
}
