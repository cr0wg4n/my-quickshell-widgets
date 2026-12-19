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

## Configuration

Everything is optional. To change settings, copy `config.example.json` to `~/.config/mystical-widgets/config.json` and keep only the keys you want. It reloads live, and it lives outside the repo, so updating with `git pull` never conflicts with your settings.

| Key | Default | Meaning |
|---|---|---|
| `theme` | `"auto"` | Color scheme, see Themes |
| `enabledWidgets` | `["clock", "stats", "appTime"]` | Which widgets show: `clock`, `gridClock`, `stats`, `appTime`. They stack in that fixed order, closing gaps |
| `corner` | `"top-right"` | `top-left`, `top-right`, `bottom-left` or `bottom-right` |
| `monitor` | `""` | Output name such as `"DP-1"` (see `hyprctl monitors`); empty = default |
| `scale` | `1` | Size multiplier, 0.5 to 3 |
| `panelTintOpacity` | `0.8` | Panel darkness, 0 to 1 (higher = darker) |
| `idleTimeoutSec` | `120` | App time pauses after this long without input; `0` = never |
| `diskPath` | `"/"` | Mount point shown by the storage ring |

## Themes

Set `theme` in the config file:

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
- **Stats**: every 2 s one shell command reads `/proc/stat` (CPU), `/proc/meminfo` (RAM), `df` (storage) and the first hwmon CPU sensor it finds (`k10temp`, `coretemp`, `zenpower`, `cpu_thermal`, `acpitz`). RAM and storage are in GiB.
- **App time**: counts one second per second for the focused window's class. Pauses when you have been idle for `idleTimeoutSec`. Saved every 10 s to `~/.local/state/quickshell-apptime-<date>.json`, one file per day, so restarts keep the counts. Uptime comes from `/proc/uptime`.

## Layout

```
shell.qml            entry point: loads the enabled widgets and stacks them
widgets/
  ClockWidget.qml
  StatsWidget.qml
  AppTimeWidget.qml
  GridClockWidget.qml   alternative clock (day as 96 squares), off by default
common/
  Theme.qml          singleton: active colors and font (picks auto or a preset)
  Palettes.qml       singleton: the fixed color schemes
  Constants.qml      singleton: defaults, plus the config.json overrides
  GlassWindow.qml    base panel: position, dark tint, desktop layer
  Ring.qml           circular gauge
  Icon.qml           tinted Lucide icon; SVGs in common/icons (ISC license)
```

## Customize

- **Settings above**: `config.json`. **Sizes, margins, intervals, paths**: defaults in `common/Constants.qml`.
- **Above windows instead of under**: change `WlrLayer.Bottom` to `WlrLayer.Top` in `common/GlassWindow.qml`.
- **New widget**: create `widgets/MyWidget.qml` with a `GlassWindow { ... }` root, then add a `LazyLoader` for it in `shell.qml` (copy an existing one) and its name to the `enabledWidgets` default in `common/Constants.qml` (or to your config).
- **New icon**: save a [Lucide](https://lucide.dev) SVG as `common/icons/<name>.svg` with `currentColor` replaced by `white`, then use `Icon { name: "<name>"; tint: Theme.primary }`.
- **Colors**: `theme` (see Themes). **Font**: `common/Theme.qml`.

## Development

`make check` stops the running widgets, loads all four, and fails on any QML warning or error (it won't catch every mistake, such as a misspelled property). Run `make start` afterwards.

## Known limits

- Up to 10 s of app-time counts are lost if the widgets are killed.
- Scaling enlarges the whole panel, so text can look slightly soft at non-integer scales.
- The temperature shows `n/a` if none of the sensors above exists.
- Not done yet: network/GPU/media widgets, mouse interaction, light themes (the presets are all dark).

## License

MIT, see `LICENSE`. The icons in `common/icons` are from [Lucide](https://lucide.dev) (ISC).

Made with ❤️ by [cr0wg4n](https://github.com/cr0wg4n)
