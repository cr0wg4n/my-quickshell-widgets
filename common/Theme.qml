pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// ML4W Material You palette, kept in sync with ~/.config/ml4w/colors/colors.json.
// Defaults are used until the file loads (or if it is missing).
QtObject {
    readonly property string font: "Fira Sans Semibold"

    property color background: "#1a1111"
    property color outline_variant: "#534340"
    property color primary: "#ffb4a5"
    property color secondary: "#e7bdb4"
    property color tertiary: "#dcc48c"
    property color on_surface_variant: "#d8c2bd"

    property var file: FileView {
        path: Quickshell.env("HOME") + "/.config/ml4w/colors/colors.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const colors = JSON.parse(text())
                for (const key in colors)
                    if (Theme.hasOwnProperty(key)) Theme[key] = colors[key] // only the keys declared above
            } catch (e) {
                console.log("bad colors.json: " + e)
            }
        }
    }
}
