# my-quickshell-widgets

![The widgets on my desktop](docs/images/my-machine.jpg)

Desktop widgets for [Quickshell](https://quickshell.org) that follow your ML4W colors:

- **Clock**: analog clock with a turning rune ring
- **Stats**: rings for CPU, RAM and storage, plus CPU temperature and power draw
- **App time**: today's time per app, and uptime
- **Globe** (off by default): spinning wireframe world with your country highlighted

They sit on the desktop, above the wallpaper and under your windows.

## Requirements

- Linux with **Hyprland** and Quickshell (Qt 6.5+)
- Fira Sans Semibold, and a font with runes (e.g. `noto-fonts`)
- ML4W for the default `auto` theme (optional, see Themes)

## Install

Clone it somewhere you will keep it, and try it:

```sh
git clone <repo-url> && cd my-quickshell-widgets
make run        # runs in the foreground, Ctrl+C to quit
```

To keep it running in the background:

```sh
make install    # starts it now (safe to run again) and prints the autostart line
```

Stop it any time with `make stop`.

### Start at login

`make install` only starts the widgets for this session. To have them start with Hyprland, add one line to your Hyprland config, inside the `hl.on("hyprland.start", function () ... end)` block. If you use the ML4W dotfiles, that block is in `~/.config/hypr/conf/autostart.lua`; otherwise it is wherever your config starts programs.

1. Run `make install` again and copy the line it prints. It already has the right path to your clone:

   ```lua
   hl.exec_cmd("sh -c 'sleep 5; exec qs -n -d -p /home/you/my-quickshell-widgets'")
   ```

2. Paste it just before the block's closing `end)`.
3. Log out and back in (or run the `qs` part in a terminal to start it now).

What it does: `-p` is the folder with `shell.qml`, `-d` runs it in the background, and `-n` skips it if it is already running, so it is safe to run twice. The `sleep 5` is for ML4W users: ML4W's startup script runs `killall qs` early, which would kill the widgets if they started first. It does no harm elsewhere.

If you move the folder, update the path. To uninstall: delete the line, run `make uninstall` (stops the widgets, removes the config if you never edited it, and deletes the saved app-time data), then delete the folder.

## Configuration

`make install` creates `~/.config/mystical-widgets/config.json` for you (a copy of `config.example.json`, never overwritten if it exists). Edit it and keep only the keys you want; without it everything uses the defaults below. Changes apply as soon as you save, and the file lives outside the repo, so `git pull` never conflicts with it. Invalid values fall back to the default (a broken JSON file is ignored and logged).

| Key | Default | Meaning |
|---|---|---|
| `theme` | `"auto"` | See Themes |
| `enabledWidgets` | `["clock", "stats", "appTime"]` | Which widgets show; also `"globe"` |
| `corner` | `"top-right"` | Also `top-left`, `bottom-left`, `bottom-right` |
| `globeCorner` | `"top-left"` | Same values as `corner`; best in a different one |
| `country` | `""` | Country on the globe, like `"BO"`; empty = from your timezone |
| `monitor` | `""` | Output name like `"DP-1"`; empty = default |
| `scale` | `1` | Size multiplier, 0.5 to 3 |
| `panelTintOpacity` | `0.8` | Panel darkness, 0 to 1 |
| `idleTimeoutSec` | `120` | App time pauses after this idle time; `0` = never |
| `diskPath` | `"/"` | Mount shown by the storage ring |

## Themes

`"auto"` (default) follows ML4W's live colors, so it changes with your wallpaper. The others are fixed and don't need ML4W. An unknown name falls back to `auto`.

| `auto` | `catppuccin-mocha` | `tokyo-night` |
|:---:|:---:|:---:|
| <img src="docs/images/theme-auto.png" width="200"> | <img src="docs/images/theme-catppuccin-mocha.png" width="200"> | <img src="docs/images/theme-tokyo-night.png" width="200"> |
| **`gruvbox-dark`** | **`nord`** | **`rose-pine`** |
| <img src="docs/images/theme-gruvbox-dark.png" width="200"> | <img src="docs/images/theme-nord.png" width="200"> | <img src="docs/images/theme-rose-pine.png" width="200"> |

To add one, copy an entry in `common/Palettes.qml`.

## Hacking

```
shell.qml        entry point: loads and stacks the enabled widgets
widgets/         one file per widget
common/          Theme, Palettes, Constants (defaults), GlassWindow (base panel), Ring, Icon
common/globe/    world map and globe shader, built by tools/make-globe.py
```

- **New widget**: a file in `widgets/` with a `GlassWindow { ... }` root, plus a `LazyLoader` in `shell.qml` (copy one, and chain its `stackOffset` like the others). Enable it by adding its name to `enabledWidgets`.
- **New icon**: put a [Lucide](https://lucide.dev) SVG in `common/icons/` with `currentColor` replaced by `white`.
- **New stat line**: echo a tagged line (`tag value`) at the end of the probe in `widgets/StatsWidget.qml`, read it in the tag loop of `parse()`, and add a row to the `Repeater` model.
- **Above windows instead of under**: use `WlrLayer.Top` in `common/GlassWindow.qml`.
- **Test**: `make check` loads every widget and fails on QML errors. It stops running widgets; use `make start` after.

Other commands: `make start`, `make stop`, `make restart`, `make logs`.

## Limits

- App time keeps its counts in `~/.local/state/quickshell-apptime-<date>.json`; up to 10 s are lost if killed.
- Temperature shows `n/a` without a `k10temp`, `coretemp`, `zenpower`, `cpu_thermal` or `acpitz` sensor.
- Power shows the battery draw when unplugged, else CPU package power from RAPL, which is root-only by default (`n/a`). To allow it until reboot: `sudo chmod o+r /sys/class/powercap/intel-rapl:*/energy_uj` (only on a single-user machine: RAPL can leak data to other users).
- The globe reads your country from the system timezone (offline); with `UTC` nothing is highlighted.
- All built-in themes are dark.

## License

MIT. Icons from [Lucide](https://lucide.dev) (ISC). Map from [Natural Earth](https://www.naturalearthdata.com) (public domain).

Made with ❤️ by [cr0wg4n](https://github.com/cr0wg4n)
