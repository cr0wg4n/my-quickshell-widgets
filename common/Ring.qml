import QtQuick

// Circular progress gauge: `value` in 0..1, drawn clockwise from 12 o'clock.
Canvas {
    property real value: 0
    property real ringRadius
    property color tint
    readonly property color track: Theme.outline_variant

    anchors.fill: parent

    Behavior on value { NumberAnimation { duration: 800; easing.type: Easing.OutCubic } }
    onValueChanged: requestPaint()
    onTintChanged: requestPaint()
    onTrackChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d")
        const start = -Math.PI / 2
        ctx.reset()
        ctx.lineWidth = 8
        ctx.lineCap = "round"

        ctx.globalAlpha = 0.5
        ctx.strokeStyle = track
        ctx.beginPath(); ctx.arc(width / 2, height / 2, ringRadius, 0, 2 * Math.PI); ctx.stroke()

        ctx.globalAlpha = 1
        ctx.strokeStyle = tint
        ctx.beginPath(); ctx.arc(width / 2, height / 2, ringRadius, start, start + Math.max(value, 0.01) * 2 * Math.PI); ctx.stroke()
    }
}
