# windowsSnap

Custom Windows 11 snapping with an AutoHotkey v2 overlay picker and direct hotkeys.

The app targets a layout that Windows Snap does not provide by default:

- 25% left column
- 50% center column
- 25% right column
- 25% left column split vertically
- 25% right column split vertically

## Current layout

```text
+----------+----------------------+----------+
| left top |                      | right top|
| or full  |        center        | or full  |
| 25%      |         50%          | 25%      |
+----------+----------------------+----------+
| left bot |                      | right bot|
+----------+----------------------+----------+
```

## Hotkeys

- `Win + Alt + Space`: open the snap picker UI for the active window
- `Win + Alt + Left`: snap the active window to the left 25%
- `Win + Alt + Up`: snap the active window to the center 50%
- `Win + Alt + Right`: snap the active window to the right 25%
- `Win + Alt + Q`: snap the active window to the top half of the left 25%
- `Win + Alt + A`: snap the active window to the bottom half of the left 25%
- `Win + Alt + E`: snap the active window to the top half of the right 25%
- `Win + Alt + D`: snap the active window to the bottom half of the right 25%
- `Win + Alt + /`: show the hotkey help dialog

## Picker UI

Press `Win + Alt + Space` while a window is focused. A centered overlay opens on that monitor, remembers the window you started from, and snaps that window when you click a region.

The tray menu also includes:

- `Open Snap Picker`
- `Show Hotkeys`
- `Reload`
- `Exit`

## Run during development

1. Install AutoHotkey v2 on Windows.
2. Run `src\WindowsSnap.ahk`.
3. Keep the script running in the tray while you work.

## Build a compiled exe

After AutoHotkey v2 is installed, compile the app with:

```powershell
.\scripts\Build-Exe.ps1
```

That produces:

```text
dist\WindowsSnap.exe
```

## Launch on startup

After building the exe, install a Startup shortcut with:

```powershell
.\scripts\Install-Startup.ps1
```

That creates a shortcut in your Windows Startup folder so `dist\WindowsSnap.exe` runs every time you sign in.

## Notes about WSL vs Windows storage

The source can live in WSL while we iterate, but for day-to-day use this project will be cleaner on the Windows filesystem because:

- AutoHotkey runs natively on Windows, not in WSL
- startup shortcuts and compiled binaries are easier to manage on NTFS
- some Windows tools behave inconsistently when launched from a UNC WSL path

If you want, the next step can be moving this repo to something like `C:\Users\johnparadise\source\windowsSnap`.

## Future upgrades

- custom config file for percentages and hotkeys
- multi-layout cycling
- per-monitor presets
- multiple picker layouts
