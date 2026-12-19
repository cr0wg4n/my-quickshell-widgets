pragma Singleton
import Quickshell.Io
import QtQuick

// Colors for every widget, chosen by Constants.theme:
//   "auto"       follow ML4W's colors.json, hot-reloaded (defaults below until it loads)
//   a preset     fixed colors from Palettes.qml
// An unknown name falls back to "auto".
QtObject {
    id: root

    readonly property string font: "Fira Sans Semibold"

    property color background: "#1a1111"
    property color outline_variant: "#534340"
    property color primary: "#ffb4a5"
    property color secondary: "#e7bdb4"
    property color tertiary: "#dcc48c"
    property color on_surface_variant: "#d8c2bd"

    readonly property var preset: Palettes.presets[Constants.theme]
    readonly property bool auto: !preset

    function apply(colors) {
        for (const key in colors)
            if (root.hasOwnProperty(key)) root[key] = colors[key] // only the keys declared above
    }

    // Reacts to Constants.theme changing, including the config file loading after startup.
    function refresh() {
        if (!preset && Constants.theme !== "auto")
            console.log("unknown theme '" + Constants.theme + "', using auto")
        if (preset) apply(preset)
        else file.reload() // back to following ML4W
    }
    onPresetChanged: refresh()
    Component.onCompleted: if (preset) refresh()

    property var file: FileView {
        path: root.auto ? Constants.colorsPath : ""
        watchChanges: true
        printErrors: false // ML4W may not be installed; defaults apply
        onFileChanged: reload()
        onLoaded: {
            try { root.apply(JSON.parse(text())) }
            catch (e) { console.log("bad colors.json: " + e) }
        }
    }
}
