param(
    [string]$Version = "dev",
    [string]$OutDir = "dist"
)

$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$outPath = Join-Path $repoRoot $OutDir

# Ensure output directory
New-Item -ItemType Directory -Force -Path $outPath | Out-Null

$zipName = "EliteHotkeyHUD-$Version.zip"
$zipPath = Join-Path $outPath $zipName

if (Test-Path $zipPath) {
    Remove-Item -Force $zipPath
}

# Files that make up the distributable package.
$include = @(
    'EliteDangerous.ahk',
    'SendKey.ahk',
    'JSON.ahk',
    'EliteDangerousConfig.json',
    'OpenEliteApps.ahk',
    'CloseEliteApps.ahk',
    'SetAudioDevice.ahk',
    'FocusElite.ahk',
    'README.md',
    'keyboard_inputs.md',
    'KeyBindings_by_Mode.md',
    'EliteDangerousDataInterface.md',
    'Custom.4.2.binds',
    'Custom.3.0.binds'
)

$paths = @()
foreach ($rel in $include) {
    $full = Join-Path $repoRoot $rel
    if (Test-Path $full) {
        $paths += $full
    }
}

if ($paths.Count -eq 0) {
    throw "No files found to package. Expected files in $repoRoot"
}

# Package from repo root so the ZIP has a clean top-level.
Push-Location $repoRoot
try {
    Compress-Archive -Path $include -DestinationPath $zipPath -Force
} finally {
    Pop-Location
}

Write-Host "Created: $zipPath"