import QtQuick
import QtQuick.Effects

// Lucide icon from ./icons, tinted with `tint` (SVGs are white strokes).
Item {
    property string name
    property color tint: "white"
    property int size: 16
    width: size; height: size

    Image {
        id: img
        anchors.fill: parent
        source: Qt.resolvedUrl("icons/" + parent.name + ".svg")
        sourceSize: Qt.size(parent.size * 2, parent.size * 2)
        visible: false
    }
    MultiEffect {
        anchors.fill: img
        source: img
        colorization: 1.0
        colorizationColor: parent.tint
    }
}
