param(
    [string]$OutputPath = ""
)

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$sourcePath = Join-Path $repoRoot "src\WindowsSnap.ahk"

if (-not (Test-Path $sourcePath)) {
    throw "Source script not found: $sourcePath"
}

if (-not $OutputPath) {
    $OutputPath = Join-Path $repoRoot "dist\WindowsSnap.exe"
}

$compilerCandidates = @(
    (Get-Command Ahk2Exe.exe -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source -First 1)
)

if ($env:ProgramFiles) {
    $compilerCandidates += Join-Path $env:ProgramFiles "AutoHotkey\Compiler\Ahk2Exe.exe"
}

if (${env:ProgramFiles(x86)}) {
    $compilerCandidates += Join-Path ${env:ProgramFiles(x86)} "AutoHotkey\Compiler\Ahk2Exe.exe"
}

$compilerCandidates += Join-Path $env:LOCALAPPDATA "Programs\AutoHotkey\Compiler\Ahk2Exe.exe"

$compilerCandidates = $compilerCandidates | Where-Object { $_ -and (Test-Path $_) }

$compilerPath = $compilerCandidates | Select-Object -First 1

if (-not $compilerPath) {
    throw "Ahk2Exe.exe was not found. Install AutoHotkey v2 first, then rerun this script."
}

$outputDir = Split-Path -Parent $OutputPath
if (-not (Test-Path $outputDir)) {
    New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
}

Write-Host "Compiling $sourcePath"
Write-Host "Using compiler $compilerPath"
Write-Host "Output $OutputPath"

& $compilerPath /in $sourcePath /out $OutputPath

if ($LASTEXITCODE -ne 0) {
    throw "Ahk2Exe failed with exit code $LASTEXITCODE"
}

Write-Host "Build complete."
