import Quickshell
import Quickshell.Wayland
import QtQuick

// Base for every widget: a desktop-level panel with a dark tint.
// Declare the design size with baseWidth/baseHeight (before Constants.scale is applied);
// children are laid out inside that design area and drawn on top of the tint.
PanelWindow {
    id: win

    property int baseWidth: Constants.dialSize
    property int baseHeight: Constants.dialSize
    property real cornerRadius: Constants.panelRadius // use baseWidth / 2 for a circle
    property int stackOffset: Constants.panelMargin   // distance from the top/bottom edge

    property string corner: Constants.corner
    readonly property bool atTop: corner.startsWith("top")
    readonly property bool atRight: corner.endsWith("right")

    // Where the next widget in the stack starts.
    readonly property int bottomEdge: stackOffset + implicitHeight + Constants.panelGap

    default property alias content: stage.data

    implicitWidth: Math.round(baseWidth * Constants.scale)
    implicitHeight: Math.round(baseHeight * Constants.scale)

    anchors { top: atTop; bottom: !atTop; right: atRight; left: !atRight }
    margins {
        top: atTop ? stackOffset : 0
        bottom: atTop ? 0 : stackOffset
        right: atRight ? Constants.panelMargin : 0
        left: atRight ? 0 : Constants.panelMargin
    }
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: Constants.layerNamespace
    WlrLayershell.layer: WlrLayer.Bottom // desktop level: above the wallpaper, under every window

    Binding { // only override the default output when one is configured
        target: win; property: "screen"
        value: Quickshell.screens.find(s => s.name === Constants.monitor) ?? Quickshell.screens[0]
        when: Constants.monitor !== ""
    }

    Item {
        id: stage
        width: win.baseWidth
        height: win.baseHeight
        scale: Constants.scale
        transformOrigin: Item.TopLeft

        Rectangle {
            anchors.fill: parent
            radius: win.cornerRadius
            color: Qt.alpha(Theme.background, Constants.panelTintOpacity)
            border { color: Theme.outline_variant; width: 1 }
        }
    }
}
