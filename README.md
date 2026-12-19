# my-quickshell-widgets

Three desktop widgets for [Quickshell](https://quickshell.org), themed from ML4W's live colors.

| Widget | Shows |
|---|---|
| **Clock** | Analog rune clock: turning rune ring, hour/minute/second hands, pulsing orb |
| **Stats** | Rings for CPU, RAM and storage (`/`), plus CPU temperature, in real units |
| **App time** | Today's time per focused app (top 5) and system uptime |

They sit on the desktop layer: above the wallpaper, under every window.

## Requirements

- Linux with **Hyprland** (the app-time widget reads Hyprland's focus events)
- Quickshell with Qt 6.5+
- ML4W dotfiles, for the colors (optional: built-in colors are used if the file is missing)
- Fira Sans Semibold and a font with Elder Futhark runes (e.g. `noto-fonts`)
- An AMD (`k10temp`) or Intel (`coretemp`) CPU sensor for the temperature; otherwise it shows `n/a`

## Run

```sh
make run       # foreground, Ctrl+C to quit
make start     # background
make stop
make restart
make logs
```

To start at login, add this inside the `hl.on("hyprland.start", ...)` block of your Hyprland config (adjust the path):

```lua
hl.exec_cmd("qs -d -p ~/Code/open-source/my-quickshell-widgets")
```

## How it works

- **Colors**: `common/Theme.qml` reads `~/.config/ml4w/colors/colors.json` and reloads when it changes, so widgets follow your wallpaper and theme with no restart.
- **Stats**: every 2 s one shell command reads `/proc/stat` (CPU), `/proc/meminfo` (RAM), `df` (storage) and the hwmon sensor (temperature). RAM and storage are in GiB.
- **App time**: counts one second per second for the focused window's class. Saved every 30 s to `~/.local/state/quickshell-apptime-<date>.json`, one file per day, so restarts keep the counts. Uptime comes from `/proc/uptime`.

## Layout

```
shell.qml            entry point: which widgets show, and how they stack
widgets/
  ClockWidget.qml
  StatsWidget.qml
  AppTimeWidget.qml
  GridClockWidget.qml   alternative clock (day as 96 squares), not loaded by default
common/
  Theme.qml          singleton: colors and font
  GlassWindow.qml    base panel: position, dark tint, desktop layer
  Ring.qml           circular gauge
  Icon.qml           tinted Lucide icon; SVGs in common/icons (ISC license)
```

## Customize

- **Darkness of the panels**: the `0.8` in `common/GlassWindow.qml` (higher = darker).
- **Above windows instead of under**: change `WlrLayer.Bottom` to `WlrLayer.Top` in `common/GlassWindow.qml`.
- **Which widgets show**: add or remove lines in `shell.qml`. To try the grid clock, add `GridClockWidget {}`.
- **New widget**: create `widgets/MyWidget.qml` with a `GlassWindow { ... }` root, then add `MyWidget {}` to `shell.qml`.
- **New icon**: save a [Lucide](https://lucide.dev) SVG as `common/icons/<name>.svg` with `currentColor` replaced by `white`, then use `Icon { name: "<name>"; tint: Theme.primary }`.
- **Colors or font**: `common/Theme.qml`.

## Known limits

- App time has no idle detection: an unattended focused window keeps counting.
- Up to 30 s of app-time counts are lost if the widgets are killed.
- Storage only reports `/`.
- Sizes are fixed pixels (no HiDPI scaling), and widgets show on the default monitor only.
