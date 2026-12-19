import Quickshell
import "common"
import "widgets"

// Entry point. Which widgets show is set in common/Constants.qml (enabledWidgets);
// they stack down the right edge, closing the gap left by any disabled one.
// GridClockWidget is an unused alternative clock.
ShellRoot {
    function on(name) { return Constants.enabledWidgets.includes(name) }

    // Bottom of the stack so far; a disabled widget passes the previous value through.
    readonly property int clockBottom: clock.item ? clock.item.bottomEdge : Constants.panelMargin
    readonly property int statsBottom: stats.item ? stats.item.bottomEdge : clockBottom

    // LazyLoader creates a widget only when active, so disabled ones run nothing.
    LazyLoader { id: clock; active: on("clock")
        ClockWidget { topOffset: Constants.panelMargin } }
    LazyLoader { id: stats; active: on("stats")
        StatsWidget { topOffset: clockBottom } }
    LazyLoader { id: appTime; active: on("appTime")
        AppTimeWidget { topOffset: statsBottom } }
}
