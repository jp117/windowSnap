#Requires AutoHotkey v2.0
#SingleInstance Force

global APP_NAME := "windowsSnap"
global HELP_TEXT := "
(
Win+Alt+Left   -> left 25%
Win+Alt+Up     -> center 50%
Win+Alt+Right  -> right 25%
Win+Alt+Q      -> left top 25% x 50%
Win+Alt+A      -> left bottom 25% x 50%
Win+Alt+E      -> right top 25% x 50%
Win+Alt+D      -> right bottom 25% x 50%
Win+Alt+/      -> show help
)"

ConfigureTray()

#!Left::SnapActiveWindow("left")
#!Up::SnapActiveWindow("center")
#!Right::SnapActiveWindow("right")
#!q::SnapActiveWindow("leftTop")
#!a::SnapActiveWindow("leftBottom")
#!e::SnapActiveWindow("rightTop")
#!d::SnapActiveWindow("rightBottom")
#!/::ShowHelp()

SnapActiveWindow(layoutName) {
    hwnd := WinExist("A")
    if !hwnd {
        return
    }

    if WinGetMinMax("ahk_id " hwnd) = 1 {
        WinRestore("ahk_id " hwnd)
    }

    target := GetTargetRect(hwnd, layoutName)
    if !IsObject(target) {
        return
    }

    WinMove(target.x, target.y, target.w, target.h, "ahk_id " hwnd)
}

GetTargetRect(hwnd, layoutName) {
    workArea := GetWindowWorkArea(hwnd)
    if !IsObject(workArea) {
        return false
    }

    width := workArea.right - workArea.left
    height := workArea.bottom - workArea.top

    leftWidth := Floor(width * 0.25)
    centerWidth := Floor(width * 0.50)
    rightWidth := width - leftWidth - centerWidth
    topHeight := Floor(height / 2)
    bottomHeight := height - topHeight

    switch layoutName {
        case "left":
            return {x: workArea.left, y: workArea.top, w: leftWidth, h: height}
        case "center":
            return {x: workArea.left + leftWidth, y: workArea.top, w: centerWidth, h: height}
        case "right":
            return {x: workArea.right - rightWidth, y: workArea.top, w: rightWidth, h: height}
        case "leftTop":
            return {x: workArea.left, y: workArea.top, w: leftWidth, h: topHeight}
        case "leftBottom":
            return {x: workArea.left, y: workArea.top + topHeight, w: leftWidth, h: bottomHeight}
        case "rightTop":
            return {x: workArea.right - rightWidth, y: workArea.top, w: rightWidth, h: topHeight}
        case "rightBottom":
            return {x: workArea.right - rightWidth, y: workArea.top + topHeight, w: rightWidth, h: bottomHeight}
        default:
            return false
    }
}

GetWindowWorkArea(hwnd) {
    WinGetPos(&winX, &winY, &winW, &winH, "ahk_id " hwnd)
    centerX := winX + Floor(winW / 2)
    centerY := winY + Floor(winH / 2)

    monitorCount := MonitorGetCount()
    loop monitorCount {
        MonitorGetWorkArea(A_Index, &left, &top, &right, &bottom)
        if centerX >= left && centerX < right && centerY >= top && centerY < bottom {
            return {left: left, top: top, right: right, bottom: bottom}
        }
    }

    MonitorGetWorkArea(1, &fallbackLeft, &fallbackTop, &fallbackRight, &fallbackBottom)
    return {left: fallbackLeft, top: fallbackTop, right: fallbackRight, bottom: fallbackBottom}
}

ConfigureTray() {
    A_TrayMenu.Add("Show Hotkeys", ShowHelpFromTray)
    A_TrayMenu.Add()
    A_TrayMenu.Add("Reload", ReloadFromTray)
    A_TrayMenu.Add("Exit", ExitFromTray)
    TraySetTip(APP_NAME)
}

ShowHelp() {
    MsgBox(HELP_TEXT, APP_NAME)
}

ShowHelpFromTray(*) {
    ShowHelp()
}

ReloadFromTray(*) {
    Reload()
}

ExitFromTray(*) {
    ExitApp()
}
