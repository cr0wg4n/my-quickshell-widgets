# my-quickshell-widgets

![The widgets on my desktop](docs/images/my-machine.jpg)
*The widgets on my machine: clock, stats rings and app time, on the desktop layer.*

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
- ML4W dotfiles for the `auto` theme (optional: pick a fixed theme instead)
- Fira Sans Semibold and a font with Elder Futhark runes (e.g. `noto-fonts`)
- An AMD (`k10temp`) or Intel (`coretemp`) CPU sensor for the temperature; otherwise it shows `n/a`

## Try it

```sh
git clone <repo-url> && cd my-quickshell-widgets
make run
```

Ctrl+C stops it. Nothing is installed; the only file it writes is the app-time counts in `~/.local/state`.

## Keep it

```sh
make install
```

Then add this to your Hyprland autostart (inside `hl.on("hyprland.start", ...)`) so it starts at login:

```lua
hl.exec_cmd("qs -n -d -c mystical-widgets")
```

Start it right now with `qs -n -d -c mystical-widgets`, stop it with `qs kill -c mystical-widgets`.
To uninstall: remove the autostart line, stop it, `make uninstall`.

`make install` is safe to run again (it just refreshes the link) and refuses to touch a real folder with the same name.

Other commands (for the repo copy): `make start`, `make stop`, `make restart`, `make logs`.

## Themes

Set `theme` in `common/Constants.qml`:

| Theme | Colors |
|---|---|
| `"auto"` (default) | Follows ML4W's live colors (`~/.config/ml4w/colors/colors.json`); changes with your wallpaper |
| `"catppuccin-mocha"`, `"tokyo-night"`, `"gruvbox-dark"`, `"nord"`, `"rose-pine"` | Fixed colors, no ML4W needed |

| `auto` | `catppuccin-mocha` | `tokyo-night` |
|:---:|:---:|:---:|
| <img src="docs/images/theme-auto.png" width="200"> | <img src="docs/images/theme-catppuccin-mocha.png" width="200"> | <img src="docs/images/theme-tokyo-night.png" width="200"> |
| **`gruvbox-dark`** | **`nord`** | **`rose-pine`** |
| <img src="docs/images/theme-gruvbox-dark.png" width="200"> | <img src="docs/images/theme-nord.png" width="200"> | <img src="docs/images/theme-rose-pine.png" width="200"> |

(`auto` shown with my current ML4W wallpaper colors; yours will match your own wallpaper.)

If ML4W isn't installed, use one of the fixed themes (`auto` falls back to a built-in palette). An unknown name falls back to `auto`.
To add a theme, add an entry with the same six colors to `common/Palettes.qml`.

## How it works

- **Colors**: with `auto`, `common/Theme.qml` reads `~/.config/ml4w/colors/colors.json` and reloads when it changes, so widgets follow your wallpaper and theme with no restart.
- **Stats**: every 2 s one shell command reads `/proc/stat` (CPU), `/proc/meminfo` (RAM), `df` (storage) and the hwmon sensor (temperature). RAM and storage are in GiB.
- **App time**: counts one second per second for the focused window's class. Saved every 30 s to `~/.local/state/quickshell-apptime-<date>.json`, one file per day, so restarts keep the counts. Uptime comes from `/proc/uptime`.

## Layout

```
shell.qml            entry point: loads the enabled widgets and stacks them
widgets/
  ClockWidget.qml
  StatsWidget.qml
  AppTimeWidget.qml
  GridClockWidget.qml   alternative clock (day as 96 squares), not loaded by default
common/
  Theme.qml          singleton: active colors and font (picks auto or a preset)
  Palettes.qml       singleton: the fixed color schemes
  Constants.qml      singleton: sizes, margins, intervals, paths
  GlassWindow.qml    base panel: position, dark tint, desktop layer
  Ring.qml           circular gauge
  Icon.qml           tinted Lucide icon; SVGs in common/icons (ISC license)
```

## Customize

- **Sizes, margins, darkness, intervals, paths**: `common/Constants.qml` (`panelTintOpacity`: higher = darker).
- **Above windows instead of under**: change `WlrLayer.Bottom` to `WlrLayer.Top` in `common/GlassWindow.qml`.
- **Which widgets show**: edit `enabledWidgets` in `common/Constants.qml` (`"clock"`, `"stats"`, `"appTime"`); the rest move up. To try the grid clock, add a `LazyLoader` for `GridClockWidget` in `shell.qml`.
- **New widget**: create `widgets/MyWidget.qml` with a `GlassWindow { ... }` root, then add `MyWidget {}` to `shell.qml`.
- **New icon**: save a [Lucide](https://lucide.dev) SVG as `common/icons/<name>.svg` with `currentColor` replaced by `white`, then use `Icon { name: "<name>"; tint: Theme.primary }`.
- **Colors**: `theme` in `common/Constants.qml` (see Themes). **Font**: `common/Theme.qml`.

## Known limits

- App time has no idle detection: an unattended focused window keeps counting.
- Up to 30 s of app-time counts are lost if the widgets are killed.
- Storage only reports `/`.
- Sizes are fixed pixels (no HiDPI scaling), and widgets show on the default monitor only.


Made with ❤️ by [cr0wg4n](https://github.com/cr0wg4n)
