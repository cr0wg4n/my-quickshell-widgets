import Quickshell
import QtQuick
import "../common"

// Analog rune clock: turning rune ring, hour marks, three hands, pulsing orb.
GlassWindow {
    cornerRadius: baseWidth / 2

    SystemClock { id: clock; precision: SystemClock.Seconds }

    // Hand angles in "clock units"; multiplied by degrees-per-unit below.
    readonly property real hours: clock.date.getHours() % 12 + clock.date.getMinutes() / 60
    readonly property real minutes: clock.date.getMinutes() + clock.date.getSeconds() / 60
    readonly property real seconds: clock.date.getSeconds()
    readonly property string runes: "ᚠᚢᚦᚨᚱᚲᚷᚹᚺᚾᛁᛃ"

    // Everything inside is positioned relative to the disc center.
    Item {
        anchors.centerIn: parent

        Rectangle { // inner ring
            width: 130; height: 130; radius: 65
            anchors.centerIn: parent
            color: "transparent"
            border { color: Theme.secondary; width: 1 }
            opacity: 0.5
        }

        Item { // rune ring, one turn every 3 minutes
            NumberAnimation on rotation { from: 0; to: 360; duration: Constants.runeRingPeriodMs; loops: Animation.Infinite }
            Repeater {
                model: 12
                Item {
                    rotation: index * 30
                    Text {
                        y: -106
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: runes[index]
                        color: Theme.tertiary
                        font.pixelSize: 18
                    }
                }
            }
        }

        Repeater { // hour marks
            model: 12
            Item {
                rotation: index * 30
                Rectangle { x: -1.5; y: -62; width: 3; height: 3; radius: 1.5; color: Theme.secondary }
            }
        }

        Item { rotation: hours * 30 // hour hand
            Rectangle { x: -2; y: -38; width: 4; height: 38; radius: 2; color: Theme.primary } }
        Item { rotation: minutes * 6 // minute hand
            Rectangle { x: -1.5; y: -56; width: 3; height: 56; radius: 1.5; color: Theme.primary } }
        Item { rotation: seconds * 6 // second hand, sweeps clockwise instead of jumping
            Behavior on rotation { RotationAnimation { direction: RotationAnimation.Clockwise; duration: 300 } }
            Rectangle { x: -0.5; y: -60; width: 1; height: 68; color: Theme.tertiary } }

        Text { // date, below the hands' pivot
            anchors.horizontalCenter: parent.horizontalCenter
            y: 36
            text: Qt.formatDateTime(clock.date, "ddd d").toUpperCase()
            color: Theme.secondary
            opacity: 0.8
            font { family: Theme.font; pixelSize: 11; letterSpacing: 1 }
        }

        Rectangle { // orb
            x: -6; y: -6; width: 12; height: 12; radius: 6
            color: Theme.tertiary
            SequentialAnimation on opacity {
                loops: Animation.Infinite
                NumberAnimation { to: 0.4; duration: 1800; easing.type: Easing.InOutSine }
                NumberAnimation { to: 1; duration: 1800; easing.type: Easing.InOutSine }
            }
        }
    }
}
