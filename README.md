# my-quickshell-widgets

![The widgets on my desktop](docs/images/my-machine.jpg)

Three desktop widgets for [Quickshell](https://quickshell.org) that follow your ML4W colors:

- **Clock**: analog clock with a turning rune ring
- **Stats**: rings for CPU, RAM and storage, plus CPU temperature
- **App time**: today's time per app, and uptime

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

1. Run `make install` again and copy the line it prints. It already has the right path to your clone, for example:

   ```lua
   hl.exec_cmd("qs -n -d -p /home/you/my-quickshell-widgets")
   ```

2. Paste it just before the block's closing `end)`.
3. Log out and back in (or just run the same `qs` command to start it now).

What the flags mean: `-p` is the folder with `shell.qml`, `-d` runs it in the background, `-n` skips it if it is already running, so the line is safe to run twice.

**ML4W users:** ML4W's own startup script runs `killall qs`, which would kill the widgets if they start too early. Use this line instead, which waits for ML4W's shell first (replace the path):

```lua
hl.exec_cmd("sh -c 'for i in $(seq 30); do pgrep -f quickshell/overview >/dev/null && break; sleep 1; done; sleep 1; exec qs -n -d -p /home/you/my-quickshell-widgets'")
```

If you move the folder, update the path in that line. To uninstall: delete the line, run `make stop`, and delete the folder.

## Configuration

Optional. Copy `config.example.json` to `~/.config/mystical-widgets/config.json` and keep the keys you want. It reloads live and lives outside the repo, so `git pull` never conflicts with it.

| Key | Default | Meaning |
|---|---|---|
| `theme` | `"auto"` | See Themes |
| `enabledWidgets` | `["clock", "stats", "appTime"]` | Which widgets show |
| `corner` | `"top-right"` | Also `top-left`, `bottom-left`, `bottom-right` |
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
```

- **New widget**: a file in `widgets/` with a `GlassWindow { ... }` root, plus a `LazyLoader` in `shell.qml` (copy one).
- **New icon**: put a [Lucide](https://lucide.dev) SVG in `common/icons/` with `currentColor` replaced by `white`.
- **Above windows instead of under**: use `WlrLayer.Top` in `common/GlassWindow.qml`.
- **Test**: `make check` loads every widget and fails on QML errors. It stops running widgets; use `make start` after.

Other commands: `make start`, `make stop`, `make restart`, `make logs`.

## Limits

- App time keeps its counts in `~/.local/state/quickshell-apptime-<date>.json`; up to 10 s are lost if killed.
- Temperature shows `n/a` without a `k10temp`, `coretemp`, `zenpower`, `cpu_thermal` or `acpitz` sensor.
- All built-in themes are dark.

## License

MIT. Icons from [Lucide](https://lucide.dev) (ISC).

Made with ❤️ by [cr0wg4n](https://github.com/cr0wg4n)
