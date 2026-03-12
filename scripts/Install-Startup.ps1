param(
    [string]$ExePath = "",
    [string]$ScriptPath = "",
    [string]$AutoHotkeyPath = "",
    [string]$ShortcutName = "windowsSnap.lnk"
)

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path

if (-not $ExePath) {
    $ExePath = Join-Path $repoRoot "dist\WindowsSnap.exe"
}

if (-not $ScriptPath) {
    $ScriptPath = Join-Path $repoRoot "src\WindowsSnap.ahk"
}

$targetPath = ""
$arguments = ""
$workingDir = ""

if (Test-Path $ExePath) {
    $resolvedExePath = (Resolve-Path $ExePath).Path
    $targetPath = $resolvedExePath
    $workingDir = Split-Path -Parent $resolvedExePath
}
else {
    if (-not (Test-Path $ScriptPath)) {
        throw "Script not found: $ScriptPath"
    }

    if (-not $AutoHotkeyPath) {
        $candidatePaths = @(
            (Join-Path $env:LOCALAPPDATA "Programs\AutoHotkey\v2\AutoHotkey64.exe"),
            (Join-Path $env:ProgramFiles "AutoHotkey\v2\AutoHotkey64.exe"),
            (Join-Path ${env:ProgramFiles(x86)} "AutoHotkey\v2\AutoHotkey64.exe")
        ) | Where-Object { $_ -and (Test-Path $_) }

        $AutoHotkeyPath = $candidatePaths | Select-Object -First 1
    }

    if (-not $AutoHotkeyPath) {
        throw "AutoHotkey runtime not found and executable not found. Install AutoHotkey v2 or build dist\\WindowsSnap.exe first."
    }

    $resolvedScriptPath = (Resolve-Path $ScriptPath).Path
    $targetPath = (Resolve-Path $AutoHotkeyPath).Path
    $arguments = '"' + $resolvedScriptPath + '"'
    $workingDir = Split-Path -Parent $resolvedScriptPath
}

$startupDir = [Environment]::GetFolderPath([Environment+SpecialFolder]::Startup)
$shortcutPath = Join-Path $startupDir $ShortcutName

$shell = New-Object -ComObject WScript.Shell
$shortcut = $shell.CreateShortcut($shortcutPath)
$shortcut.TargetPath = $targetPath
$shortcut.Arguments = $arguments
$shortcut.WorkingDirectory = $workingDir
$shortcut.Description = "Launch windowsSnap at sign-in"
$shortcut.Save()

Write-Host "Startup shortcut created: $shortcutPath"
