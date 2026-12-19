pragma Singleton
import QtQuick

// Built-in color schemes for Constants.theme. "auto" is not listed here: it means
// "follow ML4W's colors.json" (see Theme.qml). Each scheme needs the same six keys.
QtObject {
    readonly property var presets: ({
        "catppuccin-mocha": { background: "#1e1e2e", outline_variant: "#45475a", primary: "#cba6f7",
                              secondary: "#89b4fa", tertiary: "#f9e2af", on_surface_variant: "#bac2de" },
        "tokyo-night":      { background: "#1a1b26", outline_variant: "#3b4261", primary: "#7aa2f7",
                              secondary: "#bb9af7", tertiary: "#e0af68", on_surface_variant: "#a9b1d6" },
        "gruvbox-dark":     { background: "#282828", outline_variant: "#504945", primary: "#fabd2f",
                              secondary: "#8ec07c", tertiary: "#fe8019", on_surface_variant: "#d5c4a1" },
        "nord":             { background: "#2e3440", outline_variant: "#4c566a", primary: "#88c0d0",
                              secondary: "#81a1c1", tertiary: "#ebcb8b", on_surface_variant: "#d8dee9" },
        "rose-pine":        { background: "#191724", outline_variant: "#403d52", primary: "#c4a7e7",
                              secondary: "#9ccfd8", tertiary: "#f6c177", on_surface_variant: "#908caa" }
    })
}
