import Quickshell
import "widgets"

// Entry point: three widgets stacked down the right edge.
// Add or remove a line to change what shows; GridClockWidget is an unused alternative clock.
ShellRoot {
    ClockWidget { id: clock }
    StatsWidget { id: stats; topOffset: clock.topOffset + clock.implicitHeight + 14 }
    AppTimeWidget { topOffset: stats.topOffset + stats.implicitHeight + 14 }
}
