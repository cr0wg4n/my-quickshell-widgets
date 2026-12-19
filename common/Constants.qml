pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Every tunable value. Defaults live here; users override the "Settings" ones in
// ~/.config/mystical-widgets/config.json (hot-reloaded), so `git pull` never conflicts.
// QML property names must start lowercase, so these are camelCase.
QtObject {
    id: root

    // --- user config ---------------------------------------------------------
    property var user: ({})
    function opt(key, fallback) { const v = user[key]; return v === undefined ? fallback : v }

    readonly property string configPath:
        (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/mystical-widgets/config.json"

    property var configFile: FileView {
        path: root.configPath
        watchChanges: true
        printErrors: false // the file is optional
        onFileChanged: reload()
        onLoaded: {
            try { root.user = JSON.parse(text()) }
            catch (e) { console.log("bad config.json: " + e) }
        }
    }

    // --- Settings (overridable in config.json) ---------------------------------
    // Color scheme: "auto" follows ML4W's colors.json; or a name from Palettes.qml.
    readonly property string theme: opt("theme", "auto")
    // Widgets to show: "clock", "stats", "appTime" stack in this order; "globe" (off by default) has its own corner.
    readonly property var enabledWidgets: opt("enabledWidgets", ["clock", "stats", "appTime"])
    // Where the stack and the globe go; anything not in this list means the default.
    readonly property var corners: ["top-right", "top-left", "bottom-right", "bottom-left"]
    readonly property string corner: corners.includes(opt("corner", "")) ? opt("corner", "") : "top-right"
    readonly property string globeCorner: corners.includes(opt("globeCorner", "")) ? opt("globeCorner", "") : "top-left"
    readonly property string country: String(opt("country", "")).toUpperCase() // ISO code (e.g. "BO"); "" = from the timezone
    readonly property string monitor: opt("monitor", "")      // output name (e.g. "DP-1"); "" = default
    readonly property real scale: Math.max(0.5, Math.min(3, Number(opt("scale", 1)) || 1))
    readonly property real panelTintOpacity: opt("panelTintOpacity", 0.8) // higher = darker
    readonly property int idleTimeoutSec: opt("idleTimeoutSec", 120)    // app time pauses after this; 0 = never
    readonly property string diskPath: opt("diskPath", "/")             // mount shown by the storage ring

    // --- Layout ------------------------------------------------------------------
    readonly property int panelMargin: 14        // distance from the screen edge
    readonly property int panelGap: 14           // space between stacked widgets
    readonly property int panelRadius: 20
    readonly property string layerNamespace: "mystical-clock" // for compositor layer rules
    readonly property int dialSize: 240          // clock, stats and globe circles
    readonly property int cardWidth: 240         // app-time card

    // --- Timing ----------------------------------------------------------------------
    readonly property int statsIntervalMs: 2000
    readonly property int appTimeTickMs: 1000
    readonly property int appTimeSaveMs: 10000
    readonly property int runeRingPeriodMs: 180000
    readonly property int globePeriodMs: 60000   // one full turn
    readonly property int globeFrameMs: 100      // 10 fps, to save battery
    readonly property int locationIntervalMs: 60000

    // --- App time ----------------------------------------------------------------------
    readonly property int topAppsCount: 5

    // --- Paths -------------------------------------------------------------------------
    readonly property string colorsPath: Quickshell.env("HOME") + "/.config/ml4w/colors/colors.json"
    readonly property string stateDir: Quickshell.env("HOME") + "/.local/state"
}
