import Quickshell
import "common"
import "widgets"

// Entry point. Which widgets show is set by `enabledWidgets` (common/Constants.qml, or config.json);
// they stack from the chosen corner, closing the gap left by any disabled one.
ShellRoot {
    function on(name) { return Constants.enabledWidgets.includes(name) }

    // Bottom of the stack so far; a disabled widget passes the previous value through.
    readonly property int clockBottom: clock.item ? clock.item.bottomEdge : Constants.panelMargin
    readonly property int gridBottom: gridClock.item ? gridClock.item.bottomEdge : clockBottom
    readonly property int statsBottom: stats.item ? stats.item.bottomEdge : gridBottom

    // LazyLoader creates a widget only when active, so disabled ones run nothing.
    LazyLoader { id: clock; active: on("clock")
        ClockWidget { stackOffset: Constants.panelMargin } }
    LazyLoader { id: gridClock; active: on("gridClock")
        GridClockWidget { stackOffset: clockBottom } }
    LazyLoader { id: stats; active: on("stats")
        StatsWidget { stackOffset: gridBottom } }
    LazyLoader { id: appTime; active: on("appTime")
        AppTimeWidget { stackOffset: statsBottom } }
}
