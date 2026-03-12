#Requires AutoHotkey v2.0
#SingleInstance Force

global APP_NAME := "windowsSnap"
global HELP_TEXT := "
(
Win+Alt+Space  -> open snap picker UI
Win+Alt+Left   -> left 25%
Win+Alt+Up     -> center 50%
Win+Alt+Right  -> right 25%
Win+Alt+Q      -> left top 25% x 50%
Win+Alt+A      -> left bottom 25% x 50%
Win+Alt+E      -> right top 25% x 50%
Win+Alt+D      -> right bottom 25% x 50%
Win+Alt+/      -> show help
)"

global pickerGui := 0
global pickerVisible := false
global pickerTargetHwnd := 0

CoordMode("Mouse", "Screen")

ConfigureTray()

#!Space::ToggleSnapPicker()
#!Left::SnapActiveWindow("left")
#!Up::SnapActiveWindow("center")
#!Right::SnapActiveWindow("right")
#!q::SnapActiveWindow("leftTop")
#!a::SnapActiveWindow("leftBottom")
#!e::SnapActiveWindow("rightTop")
#!d::SnapActiveWindow("rightBottom")
#!/::ShowHelp()

ToggleSnapPicker() {
    global pickerVisible

    if pickerVisible {
        HideSnapPicker()
        return
    }

    ShowSnapPicker()
}

ShowSnapPicker() {
    global pickerTargetHwnd, pickerVisible

    hwnd := WinExist("A")
    if !hwnd {
        return
    }

    workArea := GetWindowWorkArea(hwnd)
    if !IsObject(workArea) {
        return
    }

    pickerTargetHwnd := hwnd
    CreateSnapPicker(workArea)
    pickerVisible := true
}

HideSnapPicker(*) {
    global pickerGui, pickerVisible, pickerTargetHwnd

    pickerVisible := false
    pickerTargetHwnd := 0

    if IsObject(pickerGui) {
        try pickerGui.Destroy()
    }

    pickerGui := 0
}

CreateSnapPicker(workArea) {
    global APP_NAME, pickerGui

    if IsObject(pickerGui) {
        try pickerGui.Destroy()
        pickerGui := 0
    }

    MouseGetPos(&mouseX, &mouseY)
    mouseWorkArea := GetPointWorkArea(mouseX, mouseY)
    if IsObject(mouseWorkArea) {
        workArea := mouseWorkArea
    }

    monitorWidth := workArea.right - workArea.left
    monitorHeight := workArea.bottom - workArea.top

    pickerWidth := Min(920, Max(620, Floor(monitorWidth * 0.58)))
    pickerHeight := Min(560, Max(420, Floor(monitorHeight * 0.50)))
    edgePadding := 12
    cursorOffset := 18

    if mouseX + cursorOffset + pickerWidth <= workArea.right - edgePadding {
        pickerX := mouseX + cursorOffset
    }
    else {
        pickerX := mouseX - pickerWidth - cursorOffset
    }

    if mouseY + cursorOffset + pickerHeight <= workArea.bottom - edgePadding {
        pickerY := mouseY + cursorOffset
    }
    else {
        pickerY := mouseY - pickerHeight - cursorOffset
    }

    if pickerX + pickerWidth > workArea.right - edgePadding {
        pickerX := workArea.right - pickerWidth - edgePadding
    }

    if pickerY + pickerHeight > workArea.bottom - edgePadding {
        pickerY := workArea.bottom - pickerHeight - edgePadding
    }

    if pickerX < workArea.left + edgePadding {
        pickerX := workArea.left + edgePadding
    }

    if pickerY < workArea.top + edgePadding {
        pickerY := workArea.top + edgePadding
    }

    pickerWindow := Gui("+AlwaysOnTop -Caption +ToolWindow +Border", APP_NAME " Snap Picker")
    pickerWindow.BackColor := "E7ECF4"
    pickerWindow.MarginX := 20
    pickerWindow.MarginY := 20
    pickerWindow.OnEvent("Close", HideSnapPicker)
    pickerWindow.OnEvent("Escape", HideSnapPicker)

    surfaceMargin := 18
    surfaceX := 12
    surfaceY := 12
    surfaceW := pickerWidth - 24
    surfaceH := pickerHeight - 24

    pickerWindow.Add("Text", Format("x{} y{} w{} h{} BackgroundFAFBFD Border", surfaceX, surfaceY, surfaceW, surfaceH), "")

    headerX := surfaceX + surfaceMargin
    headerY := surfaceY + surfaceMargin
    headerW := surfaceW - (surfaceMargin * 2)

    pickerWindow.SetFont("s8 c6B7280", "Segoe UI Semibold")
    pickerWindow.Add("Text", Format("x{} y{} w{} BackgroundTrans", headerX, headerY, headerW), APP_NAME)

    pickerWindow.SetFont("s18 c111827", "Segoe UI Semibold")
    pickerWindow.Add("Text", Format("x{} y{} w{} BackgroundTrans", headerX, headerY + 18, headerW), "Choose a snap zone")

    pickerWindow.SetFont("s9 c5B6472", "Segoe UI")
    pickerWindow.Add("Text", Format("x{} y{} w{} BackgroundTrans", headerX, headerY + 54, headerW), "Click a card to move the selected window. Press Esc to close.")

    helperW := 190
    pickerWindow.SetFont("s8 c4B5563", "Segoe UI Semibold")
    pickerWindow.Add("Text", Format("x{} y{} w{} Right BackgroundTrans", surfaceX + surfaceW - surfaceMargin - helperW, headerY + 2, helperW), "Hotkey  Win + Alt + Space")

    layoutX := headerX
    layoutY := headerY + 92
    layoutW := headerW
    layoutH := surfaceH - (layoutY - surfaceY) - surfaceMargin
    columnGap := 14
    rowGap := 14
    usableW := layoutW - (columnGap * 2)
    leftW := Floor(usableW * 0.25)
    centerW := Floor(usableW * 0.50)
    rightW := usableW - leftW - centerW
    topStripH := 54
    splitY := layoutY + topStripH + rowGap
    splitH := layoutH - topStripH - rowGap
    topH := Floor((splitH - rowGap) / 2)
    bottomH := splitH - topH - rowGap
    leftX := layoutX
    centerX := leftX + leftW + columnGap
    rightX := centerX + centerW + columnGap

    AddZoneCard(pickerWindow, "left", "Left", "25%", "Win+Alt+Left", leftX, layoutY, leftW, topStripH, "D6E4FF", "274C77")
    AddZoneCard(pickerWindow, "right", "Right", "25%", "Win+Alt+Right", rightX, layoutY, rightW, topStripH, "DCECCB", "355E3B")
    AddZoneCard(pickerWindow, "center", "Center", "50%", "Win+Alt+Up", centerX, layoutY, centerW, layoutH, "F6D9C4", "7C3F00")
    AddZoneCard(pickerWindow, "leftTop", "Left Top", "25% x 50%", "Win+Alt+Q", leftX, splitY, leftW, topH, "C7D9F7", "1D3557")
    AddZoneCard(pickerWindow, "leftBottom", "Left Bottom", "25% x 50%", "Win+Alt+A", leftX, splitY + topH + rowGap, leftW, bottomH, "BFD0EE", "1D3557")
    AddZoneCard(pickerWindow, "rightTop", "Right Top", "25% x 50%", "Win+Alt+E", rightX, splitY, rightW, topH, "CFE6C3", "274E13")
    AddZoneCard(pickerWindow, "rightBottom", "Right Bottom", "25% x 50%", "Win+Alt+D", rightX, splitY + topH + rowGap, rightW, bottomH, "BCD9AF", "274E13")

    pickerGui := pickerWindow
    pickerWindow.Show(Format("x{} y{} w{} h{}", pickerX, pickerY, pickerWidth, pickerHeight))
    WinSetTransparent(248, "ahk_id " pickerWindow.Hwnd)
}

AddZoneCard(gui, layoutName, title, subtitle, hint, x, y, w, h, backgroundColor, accentColor) {
    titleX := x + 16
    titleY := y + 14
    bodyW := w - 32

    card := gui.Add("Text", Format("x{} y{} w{} h{} Border +0x100 Background{}", x, y, w, h, backgroundColor), "")
    card.OnEvent("Click", SelectSnapZone.Bind(layoutName))

    accent := gui.Add("Text", Format("x{} y{} w6 h{} +0x100 Background{}", x, y, h, accentColor), "")
    accent.OnEvent("Click", SelectSnapZone.Bind(layoutName))

    gui.SetFont("s8 c4B5563", "Segoe UI Semibold")
    hintText := gui.Add("Text", Format("x{} y{} w{} Right +0x100 BackgroundTrans", titleX, titleY, bodyW), hint)
    hintText.OnEvent("Click", SelectSnapZone.Bind(layoutName))

    gui.SetFont("s15 c111827", "Segoe UI Semibold")
    titleText := gui.Add("Text", Format("x{} y{} w{} +0x100 BackgroundTrans", titleX, titleY + 20, bodyW), title)
    titleText.OnEvent("Click", SelectSnapZone.Bind(layoutName))

    gui.SetFont("s10 c374151", "Segoe UI")
    subtitleText := gui.Add("Text", Format("x{} y{} w{} +0x100 BackgroundTrans", titleX, titleY + 50, bodyW), subtitle)
    subtitleText.OnEvent("Click", SelectSnapZone.Bind(layoutName))

    return card
}

SelectSnapZone(layoutName, *) {
    global pickerTargetHwnd

    hwnd := pickerTargetHwnd
    HideSnapPicker()

    if SnapWindowByLayout(hwnd, layoutName) {
        try WinActivate("ahk_id " hwnd)
    }
}

SnapActiveWindow(layoutName) {
    hwnd := GetSnapTargetHwnd()
    if !hwnd {
        return
    }

    HideSnapPicker()
    SnapWindowByLayout(hwnd, layoutName)
}

GetSnapTargetHwnd() {
    global pickerVisible, pickerTargetHwnd

    if pickerVisible && pickerTargetHwnd && WinExist("ahk_id " pickerTargetHwnd) {
        return pickerTargetHwnd
    }

    return WinExist("A")
}

SnapWindowByLayout(hwnd, layoutName) {
    if !hwnd || !WinExist("ahk_id " hwnd) {
        return false
    }

    if WinGetMinMax("ahk_id " hwnd) = 1 {
        WinRestore("ahk_id " hwnd)
    }

    target := GetTargetRect(hwnd, layoutName)
    if !IsObject(target) {
        return false
    }

    frameInsets := GetVisibleFrameInsets(hwnd)
    moveX := target.x
    moveY := target.y
    moveW := target.w
    moveH := target.h

    if IsObject(frameInsets) {
        moveX := target.x - frameInsets.left
        moveY := target.y - frameInsets.top
        moveW := target.w + frameInsets.left + frameInsets.right
        moveH := target.h + frameInsets.top + frameInsets.bottom
    }

    WinMove(moveX, moveY, moveW, moveH, "ahk_id " hwnd)
    return true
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

    return GetPointWorkArea(centerX, centerY, true)
}

GetPointWorkArea(x, y, useWorkArea := true) {
    monitorCount := MonitorGetCount()
    loop monitorCount {
        if useWorkArea {
            MonitorGetWorkArea(A_Index, &left, &top, &right, &bottom)
        }
        else {
            MonitorGet(A_Index, &left, &top, &right, &bottom)
        }

        if x >= left && x < right && y >= top && y < bottom {
            return {left: left, top: top, right: right, bottom: bottom}
        }
    }

    if useWorkArea {
        MonitorGetWorkArea(1, &fallbackLeft, &fallbackTop, &fallbackRight, &fallbackBottom)
    }
    else {
        MonitorGet(1, &fallbackLeft, &fallbackTop, &fallbackRight, &fallbackBottom)
    }

    return {left: fallbackLeft, top: fallbackTop, right: fallbackRight, bottom: fallbackBottom}
}

GetVisibleFrameInsets(hwnd) {
    WinGetPos(&outerX, &outerY, &outerW, &outerH, "ahk_id " hwnd)

    rect := Buffer(16, 0)
    result := DllCall(
        "dwmapi\DwmGetWindowAttribute",
        "ptr", hwnd,
        "uint", 9,
        "ptr", rect.Ptr,
        "uint", rect.Size,
        "int"
    )

    if result != 0 {
        return false
    }

    visibleLeft := NumGet(rect, 0, "int")
    visibleTop := NumGet(rect, 4, "int")
    visibleRight := NumGet(rect, 8, "int")
    visibleBottom := NumGet(rect, 12, "int")

    return {
        left: visibleLeft - outerX,
        top: visibleTop - outerY,
        right: (outerX + outerW) - visibleRight,
        bottom: (outerY + outerH) - visibleBottom
    }
}

ConfigureTray() {
    A_TrayMenu.Add("Open Snap Picker", OpenPickerFromTray)
    A_TrayMenu.Add("Show Hotkeys", ShowHelpFromTray)
    A_TrayMenu.Add()
    A_TrayMenu.Add("Reload", ReloadFromTray)
    A_TrayMenu.Add("Exit", ExitFromTray)
    A_IconTip := APP_NAME
}

ShowHelp() {
    MsgBox(HELP_TEXT, APP_NAME)
}

OpenPickerFromTray(*) {
    ShowSnapPicker()
}

ShowHelpFromTray(*) {
    ShowHelp()
}

ReloadFromTray(*) {
    Reload()
}

ExitFromTray(*) {
    HideSnapPicker()
    ExitApp()
}
