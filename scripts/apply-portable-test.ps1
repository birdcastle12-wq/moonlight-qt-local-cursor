param(
    [string]$InstalledMoonlightDir = "C:\Program Files\Moonlight Game Streaming",
    [string]$CustomExePath = ".\build\deploy-x64-release\Moonlight.exe",
    [string]$TargetDir = ".\Moonlight_Custom",
    [switch]$UseFullDeploy,
    [string]$DeployDir = ".\build\deploy-x64-release",
    [switch]$Launch
)

$ErrorActionPreference = "Stop"

Write-Host "=== Moonlight Custom Portable Test Setup ===" -ForegroundColor Cyan

if (Test-Path $TargetDir) {
    Write-Host "Removing existing $TargetDir..." -ForegroundColor Yellow
    Remove-Item -Path $TargetDir -Recurse -Force
}
New-Item -ItemType Directory -Path $TargetDir | Out-Null

if ($UseFullDeploy) {
    if (-not (Test-Path $DeployDir)) {
        throw "Deploy directory not found: $DeployDir"
    }
    Write-Host "Copying full deploy bundle from $DeployDir to $TargetDir..." -ForegroundColor Cyan
    Copy-Item -Path "$DeployDir\*" -Destination $TargetDir -Recurse -Force
} else {
    if (-not (Test-Path $InstalledMoonlightDir)) {
        throw "Installed Moonlight folder not found: $InstalledMoonlightDir"
    }
    if (-not (Test-Path $CustomExePath)) {
        throw "Built Moonlight.exe not found: $CustomExePath"
    }

    Write-Host "Copying existing installed Moonlight files (read-only source) from:" -ForegroundColor Cyan
    Write-Host "  $InstalledMoonlightDir -> $TargetDir"
    Copy-Item -Path "$InstalledMoonlightDir\*" -Destination $TargetDir -Recurse -Force

    Write-Host "Overwriting Moonlight.exe with custom build from $CustomExePath..." -ForegroundColor Cyan
    Copy-Item -Path $CustomExePath -Destination (Join-Path $TargetDir "Moonlight.exe") -Force
}

# Ensure portable.dat is absent so existing Windows Registry host list (Apollo) & settings are preserved
$PortableMarker = Join-Path $TargetDir "portable.dat"
if (Test-Path $PortableMarker) {
    Remove-Item -Path $PortableMarker -Force
    Write-Host "Removed portable.dat to preserve existing host (Apollo) list & settings." -ForegroundColor Yellow
}

$FinalExe = Join-Path (Resolve-Path $TargetDir) "Moonlight.exe"
Write-Host ""
Write-Host "Ready! Custom Moonlight path: $FinalExe" -ForegroundColor Green
Write-Host "Original installation at '$InstalledMoonlightDir' was NOT modified." -ForegroundColor Green
Write-Host "Note: If Moonlight.exe reports a missing Qt6 DLL entry point due to Qt version mismatch," -ForegroundColor Yellow
Write-Host "      re-run with: .\scripts\apply-portable-test.ps1 -UseFullDeploy" -ForegroundColor Yellow

if ($Launch) {
    Write-Host "Launching $FinalExe..." -ForegroundColor Cyan
    Start-Process -FilePath $FinalExe -WorkingDirectory (Split-Path $FinalExe)
}
