pragma Singleton
import Quickshell
import QtQuick

// Tunable values in one place. QML property names must start lowercase,
// so these are camelCase (UPPER_CASE is not allowed for properties).
QtObject {
    // Widgets to show, stacked top to bottom in this order. Remove a name to disable it.
    // Available: "clock", "stats", "appTime"
    readonly property var enabledWidgets: ["clock", "stats", "appTime"]

    // Color scheme: "auto" follows ML4W's colors.json live; or one of the names in Palettes.qml
    // ("catppuccin-mocha", "tokyo-night", "gruvbox-dark", "nord", "rose-pine").
    readonly property string theme: "auto"

    // Panels
    readonly property int panelMargin: 14        // distance from the screen's right edge
    readonly property int panelGap: 14           // vertical space between stacked widgets
    readonly property int panelRadius: 20
    readonly property real panelTintOpacity: 0.8 // higher = darker
    readonly property string layerNamespace: "mystical-clock"

    // Sizes
    readonly property int dialSize: 240          // clock and stats circles
    readonly property int cardWidth: 240         // app-time card

    // Timing
    readonly property int statsIntervalMs: 2000
    readonly property int appTimeTickMs: 1000
    readonly property int appTimeSaveMs: 30000
    readonly property int runeRingPeriodMs: 180000

    // App time
    readonly property int topAppsCount: 5

    // Paths
    readonly property string colorsPath: Quickshell.env("HOME") + "/.config/ml4w/colors/colors.json"
    readonly property string stateDir: Quickshell.env("HOME") + "/.local/state"
}
