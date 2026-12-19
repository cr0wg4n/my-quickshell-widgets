import Quickshell
import Quickshell.Wayland
import QtQuick

// Base for every widget: a desktop-level, right-aligned panel with a dark tint.
// Hyprland blurs it through the shared namespace (see README).
// Children declared in a widget are drawn on top of the tint.
PanelWindow {
    property int topOffset: 14
    property real cornerRadius: 20 // use width / 2 for a circle

    anchors { top: true; right: true }
    margins { top: topOffset; right: 14 }
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "mystical-clock"
    WlrLayershell.layer: WlrLayer.Bottom // desktop level: above the wallpaper, under every window

    Rectangle {
        anchors.fill: parent
        radius: cornerRadius
        color: Qt.alpha(Theme.background, 0.8)
        border { color: Theme.outline_variant; width: 1 }
    }
}
