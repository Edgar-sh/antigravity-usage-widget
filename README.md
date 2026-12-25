# Antigravity usage widget for Quickshell

A desktop and lock screen widget for Hyprland setups running Quickshell with `illogical-impulse` (`qs -c ii`). It displays the remaining 5-hour and weekly quotas for Gemini models by calling `agy usage --json`.

## What it does

- Polls `agy usage --json` every 5 minutes by default, and skips overlapping runs.
- Shows only the `gemini-5h` and `gemini-weekly` buckets.
- Renders straight onto the wallpaper with adaptive text color and no card background.
- Supports two visual styles: `rings` (two anti-aliased `Canvas` gauges) and `minimal` (large stacked numbers matching the digital clock).
- Turns the active gauge and percentage to the theme's error color when remaining quota drops to 20% or lower.
- Updates countdown labels locally once a minute without calling `agy` again.
- Triggers a manual refresh when you double-click either gauge.
- Works on the lock screen when enabled.

## Requirements

- Hyprland with Quickshell and the `illogical-impulse` config at `~/.config/quickshell/ii`
- The Antigravity CLI (`agy`) logged in and reachable at `~/.local/bin/agy` (or set a custom path with `agyPath`)

Quickshell often runs with a reduced `PATH` such as `/usr/local/bin:/usr/bin` that omits `~/.local/bin`, so `AntigravityUsage.qml` resolves `~/.local/bin/agy` explicitly instead of relying on `PATH`.

## Install

1. Copy the new QML files into your Quickshell config directory:

```bash
cp services/AntigravityUsage.qml ~/.config/quickshell/ii/services/
mkdir -p ~/.config/quickshell/ii/modules/ii/background/widgets/antigravityUsage
cp modules/ii/background/widgets/antigravityUsage/*.qml \
  ~/.config/quickshell/ii/modules/ii/background/widgets/antigravityUsage/
```

2. Apply the three patches from your Quickshell config root (back up those files first, especially if your dotfiles are updated separately):

```bash
cd ~/.config/quickshell/ii
patch -p1 < /path/to/repo/patches/Config.qml.patch
patch -p1 < /path/to/repo/patches/Background.qml.patch
patch -p1 < /path/to/repo/patches/BackgroundConfig.qml.patch
```

3. If Quickshell doesn't reload automatically, restart `qs -c ii`. Check logs with:

```bash
qs log -c ii
```

## Configuration

Settings live under **Background > Widget: Antigravity Usage** in the `illogical-impulse` settings window (`settings.qml`), and persist in `~/.config/illogical-impulse/config.json` under `background.widgets.antigravityUsage`.

| Key | Default | Description |
| --- | --- | --- |
| `enable` | `true` | Turns the widget and polling timer on or off. |
| `showOnLockScreen` | `true` | Keeps the widget visible while the screen is locked. |
| `placementStrategy` | `"followClock"` | One of `followClock`, `free`, `leastBusy`, or `mostBusy`. |
| `layout` | `"stacked-left"` | Used with `followClock`. Choices: `stacked-left`, `split-5h-left`, `split-weekly-left`. |
| `style` | `"rings"` | Visual mode: `rings` or `minimal`. |
| `showConsumed` | `false` | Show consumed percentage instead of remaining percentage. |
| `showResetTime` | `true` | Show the time left until each bucket resets. |
| `refreshIntervalSec` | `300` | Polling interval in seconds (minimum enforced in code is 30). |
| `agyPath` | `""` | Optional full path to the `agy` binary. Defaults to `~/.local/bin/agy`. |
| `x`, `y` | `80`, `120` | Saved position used in `free` mode. |

In `followClock` mode, the widget moves automatically with the clock when the wallpaper changes or when the screen locks, and reuses the clock's adaptive text color without running a second wallpaper analysis.

- `stacked-left` stacks both gauges vertically on the left of the clock (or flips to the right if the clock is too close to the left edge).
- `split-5h-left` places the 5-hour gauge at the top left of the clock and the weekly gauge at the bottom right.
- `split-weekly-left` swaps those two corners.

In both split modes, the widget disables mouse handling on its root container so it never blocks clicking or dragging the clock. Each gauge has its own `MouseArea` for double-click refresh.

## IPC commands

You can trigger a refresh or inspect the cached state from a terminal or keybind:

```bash
qs -c ii ipc call antigravityUsage refresh
qs -c ii ipc call antigravityUsage status
```

`status` returns a JSON object containing `enabled`, `loading`, `hasData`, `lastUpdated`, `error`, `gemini5h`, `geminiWeekly`, and `agyBin`.

## Layout of this repository

- `services/AntigravityUsage.qml` fetches and parses `agy usage --json`, runs the timer, and registers the IPC handler.
- `modules/ii/background/widgets/antigravityUsage/AntigravityUsageWidget.qml` handles placement, lock screen visibility, and mode switching.
- `modules/ii/background/widgets/antigravityUsage/AntigravityHeader.qml` renders the header label and loading/error text.
- `modules/ii/background/widgets/antigravityUsage/AntigravityRingGauge.qml` draws an individual ring gauge on a `Canvas` (avoiding `gapAngle` artifacts at 0% and 100%).
- `modules/ii/background/widgets/antigravityUsage/AntigravityMinimalRow.qml` renders a single row for the `minimal` style.
- `patches/` holds the diffs against `modules/common/Config.qml`, `modules/ii/background/Background.qml`, and `modules/settings/BackgroundConfig.qml`.

## Notes

- Widget labels shown on screen are currently in Portuguese (`5 horas`, `Semanal`, `restante`, `usado`, `reseta em ...`). Edit the QML files directly if you want another language.
- If `agy usage --json` fails temporarily, the service keeps the last valid values until the next successful run.
