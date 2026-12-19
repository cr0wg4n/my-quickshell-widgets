import Quickshell.Io
import QtQuick
import "../common"

// Spinning wireframe globe with the laptop's country highlighted. The country comes from the system
// timezone (offline, no IP lookup) unless Constants.country overrides it.
GlassWindow {
    id: root
    cornerRadius: baseWidth / 2
    corner: Constants.globeCorner

    property string code: "" // ISO code like "BO"; empty when unknown (e.g. timezone UTC)
    property real lat: 0     // degrees, of the timezone's main city
    property real lon: 0

    property real turn: 0    // 0..1, part of a full turn done

    // Prints "code <tab> coordinates <tab> ..." from the system's timezone tables, or nothing.
    Process {
        id: locate
        // $1 is the configured country; tzdata.zi maps old zone names to current ones.
        command: ["sh", "-c",
            "cd /usr/share/zoneinfo || exit 0; " +
            "if [ -n \"$1\" ]; then row=$(awk -F'\\t' -v c=\"$1\" '$1 == c { print; exit }' zone.tab); else " +
            "zone=$(readlink /etc/localtime | sed 's|.*/zoneinfo/||'); " +
            "find_zone() { awk -F'\\t' -v z=\"$1\" 'z && $3 == z { print; exit }' zone.tab; }; " +
            "row=$(find_zone \"$zone\"); " +
            "[ -n \"$row\" ] || row=$(find_zone \"$(awk -v z=\"$zone\" '$1 == \"L\" && $3 == z { print $2 }' tzdata.zi)\"); fi; " +
            "echo \"$row\"",
            "sh", Constants.country]
        onCommandChanged: running = true
        stdout: StdioCollector { onStreamFinished: root.parse(text) }
    }
    Timer { // notices timezone changes while travelling
        interval: Constants.locationIntervalMs; running: true; repeat: true; triggeredOnStart: true
        onTriggered: locate.running = true
    }

    function parse(output) {
        const [newCode, coords] = output.trim().split("\t")
        const parts = /^([+-]\d+)([+-]\d+)$/.exec(coords ?? "")
        code = parts ? newCode : ""
        lat = parts ? degrees(parts[1], 2) : 0
        lon = parts ? degrees(parts[2], 3) : 0
    }

    // ISO 6709 "±DDMM" or "±DDMMSS" (three degree digits for longitude) to decimal degrees.
    function degrees(text, digits) {
        const at = (from, length) => Number(text.substr(1 + from, length) || 0)
        const value = at(0, digits) + at(digits, 2) / 60 + at(digits + 2, 2) / 3600
        return text[0] === "-" ? -value : value
    }

    // A slow timer instead of an animation: redrawing at the full refresh rate would waste battery.
    Timer {
        interval: Constants.globeFrameMs; running: true; repeat: true
        onTriggered: root.turn = (Date.now() % Constants.globePeriodMs) / Constants.globePeriodMs
    }

    Image {
        id: world
        source: Qt.resolvedUrl("../common/globe/world.png")
        visible: false
        smooth: false // the country letters must not be blended
    }

    ShaderEffect {
        id: globe
        width: 208; height: 208
        anchors.centerIn: parent

        readonly property real rad: Math.PI / 180
        property var map: world
        property real spin: -root.turn * 2 * Math.PI // eastwards, like the Earth
        property real tilt: Math.max(-25, Math.min(25, root.lat)) * rad // lean towards the country
        property real pixel: 2 / (width * Constants.scale)
        property real pulse: root.turn * Constants.globePeriodMs / 2000 % 1
        property real hasPin: root.code ? 1 : 0
        property vector2d pin: Qt.vector2d(root.lon * rad, root.lat * rad)
        property vector2d country: root.code
            ? Qt.vector2d(root.code.charCodeAt(0) - 64, root.code.charCodeAt(1) - 64) : Qt.vector2d(0, 0)
        property color ocean: Theme.background
        property color line: Theme.primary
        property color highlight: Theme.tertiary
        fragmentShader: Qt.resolvedUrl("../common/globe/globe.frag.qsb")
    }
}
