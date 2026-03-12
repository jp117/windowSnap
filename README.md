# windowsSnap

First pass of a custom Windows snapping tool for Windows 11.

The initial prototype uses AutoHotkey v2 to move the active window into a layout that Windows Snap does not provide by default:

- 25% left column
- 50% center column
- 25% right column
- 25% left column split vertically
- 25% right column split vertically

## Why this approach

This is the fastest path to a working prototype with custom hotkeys and monitor-aware window placement. It keeps the repo small while proving the layout logic before investing in a tray app or a native Windows service.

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

- `Win + Alt + Left`: snap active window to the left 25%
- `Win + Alt + Up`: snap active window to the center 50%
- `Win + Alt + Right`: snap active window to the right 25%
- `Win + Alt + Q`: snap active window to the top half of the left 25%
- `Win + Alt + A`: snap active window to the bottom half of the left 25%
- `Win + Alt + E`: snap active window to the top half of the right 25%
- `Win + Alt + D`: snap active window to the bottom half of the right 25%
- `Win + Alt + /`: show the hotkey help dialog

## Install

1. Install AutoHotkey v2 on Windows.
2. Run `src/WindowsSnap.ahk` from Windows.
3. Keep the script running in the tray while you work.

## Notes about WSL vs Windows storage

The source can live in WSL while we iterate, but for day-to-day use this project will be cleaner on the Windows filesystem because:

- AutoHotkey runs natively on Windows, not in WSL
- startup shortcuts and compiled binaries are easier to manage on NTFS
- some Windows tools behave inconsistently when launched from a UNC WSL path

If you want, the next step can be moving this repo to something like `C:\Users\johnparadise\source\windowsSnap`.

## Future upgrades

- tray UI for selecting layouts
- custom config file for percentages and hotkeys
- multi-layout cycling
- per-monitor presets
- startup registration
- compiled `.exe` release
