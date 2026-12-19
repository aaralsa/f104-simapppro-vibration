# F-104 Starfighter vibration support installer for WinWing SimAppPro
# https://github.com/aaralsa/f104-simapppro-vibration
#
# What it does (see README.md for details):
#   1. Adds the F-104 to SimAppPro's aircraft list (one file in Program
#      Files - a backup named app.asar.bak is created first if none exists).
#   2. Creates F-104G vibration curves by copying one of WinWing's own jet
#      profiles already in YOUR SimAppPro installation.
#   3. Creates the per-device profile for your connected WinWing devices.
#
# Run:  Double-click install.bat (easiest), or from a terminal:
#       powershell -ExecutionPolicy Bypass -File .\install.ps1

$ErrorActionPreference = 'Stop'

# If anything fails, show the error and wait - never let the window vanish.
trap {
    Write-Host ""
    Write-Host "ERROR: $_" -ForegroundColor Red
    Write-Host "Setup did not finish. Nothing after this point was changed."
    Read-Host "Press Enter to close"
    exit 1
}

# Files extracted from a GitHub ZIP carry Windows' "downloaded from the
# internet" mark; clear it so the elevated re-launch below isn't blocked.
Get-ChildItem -LiteralPath $PSScriptRoot -Recurse -File | Unblock-File -ErrorAction SilentlyContinue

# ---- tell the user what is about to happen, and ask first --------------------
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host ""
    Write-Host "F-104 Starfighter - WinWing SimAppPro vibration setup" -ForegroundColor Cyan
    Write-Host "====================================================="
    Write-Host "This script will:"
    Write-Host "  1. Close SimAppPro."
    Write-Host "  2. Add 'F-104' to SimAppPro's aircraft list (one file in Program"
    Write-Host "     Files - a backup named app.asar.bak is created first)."
    Write-Host "  3. Create F-104G vibration curves from a jet profile already in"
    Write-Host "     your SimAppPro installation."
    Write-Host "  4. Restart SimAppPro."
    Write-Host ""
    Write-Host "It downloads nothing, sends nothing, and everything is reversible"
    Write-Host "(see README.md). Feel free to read this script before continuing."
    Write-Host ""
    Read-Host "Press Enter to continue (or close this window to cancel)"
    # app.asar lives in Program Files, so re-launch ourselves elevated
    Write-Host "Requesting administrator rights (needed for step 2)..."
    Start-Process powershell -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -NoExit -File `"$PSCommandPath`""
    exit
}

$sap = 'C:\Program Files (x86)\SimAppPro'
if (-not (Test-Path "$sap\SimAppPro.exe")) {
    $sap = Read-Host "SimAppPro not found in the default location. Enter its install folder"
    if (-not (Test-Path "$sap\SimAppPro.exe")) { throw "SimAppPro.exe not found in '$sap'" }
}
$asar   = "$sap\resources\app.asar"
$events = "$sap\resources\app.asar.unpacked\Events\DynamicVibrationMotor\DCS"
$shake  = "$env:APPDATA\SimAppPro\ShakeEffect"
$unit   = 'F-104G'   # the name DCS reports for the flyable Starfighter
# Default-curve donors, first one found wins (WinWing ships identical default
# curves for these jets; the Mirage F1 is the other Aerges module).
$donors = @('Mirage-F1CE', 'F-5E-3', 'MIG-21Bis', 'F-16C_50')
# Per-device profile donors (your own tuned curves), first one found wins.
$activeDonors = @('F-100D', 'Mirage-F1CE', 'F-5E-3', 'MIG-21Bis', 'F-16C_50', 'FA-18C_hornet')

Write-Host "Closing SimAppPro..."
Stop-Process -Name SimAppPro, SimLogic, WWTMap -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 4
Stop-Process -Name SimAppPro, SimLogic, WWTMap -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2

# ---- 1. patch the aircraft list inside app.asar -----------------------------
# The list maps a DCS module folder (Mods\aircraft\<key>) to the unit names it
# contains. The replaced entry ("MiG-29G") is keyed on a module folder name
# that no DCS install has - the MiG-29G is reached through the separate
# "Flaming Cliffs" entry, which is untouched. The replacement is byte-length
# identical, so the asar file index stays valid.
$oldStr = '"MiG-29G":["MiG-29G"]'
$newStr = '"F-104":   ["F-104G"]'
if ($oldStr.Length -ne $newStr.Length) { throw "internal error: patch strings differ in length" }

$enc   = [Text.Encoding]::GetEncoding(28591)  # Latin-1: 1 char == 1 byte
$bytes = [IO.File]::ReadAllBytes($asar)
$text  = $enc.GetString($bytes)

if ($text.Contains('"F-104"')) {
    Write-Host "app.asar already lists the F-104 - skipping patch."
} elseif (-not $text.Contains($oldStr)) {
    Write-Warning "Aircraft map not found in app.asar (SimAppPro update changed it?). Skipping patch - the F-104 tile may not appear, but in-game vibration will still work."
} else {
    if (-not (Test-Path "$asar.bak")) {
        Write-Host "Backing up app.asar -> app.asar.bak (this can take a moment)..."
        Copy-Item $asar "$asar.bak"
    }
    $newBytes = $enc.GetBytes($newStr)
    $count = 0
    $idx = $text.IndexOf($oldStr, [StringComparison]::Ordinal)
    while ($idx -ge 0) {
        [Array]::Copy($newBytes, 0, $bytes, $idx, $newBytes.Length)
        $count++
        $idx = $text.IndexOf($oldStr, $idx + 1, [StringComparison]::Ordinal)
    }
    [IO.File]::WriteAllBytes($asar, $bytes)
    Write-Host "Patched app.asar ($count occurrence(s)). Backup: app.asar.bak"
}
$bytes = $null; $text = $null

# ---- 2. default vibration curves ---------------------------------------------
$donor = $donors | Where-Object { Test-Path "$events\$_" } | Select-Object -First 1
if (-not $donor) {
    Write-Warning "No donor jet profile found in SimAppPro - is your SimAppPro up to date?"
} else {
    if (-not (Test-Path "$events\$unit")) {
        Copy-Item "$events\$donor" "$events\$unit" -Recurse
        Write-Host "Created default profile: Events\...\DCS\$unit (from $donor)"
    }
    if ((Test-Path "$shake\default\DCS\$donor") -and -not (Test-Path "$shake\default\DCS\$unit")) {
        Copy-Item "$shake\default\DCS\$donor" "$shake\default\DCS\$unit" -Recurse
    }
}

# ---- 3. per-device profile (carries your real device IDs) --------------------
if (Test-Path "$shake\active\DCS\$unit") {
    Write-Host "Keeping your existing $unit curves."
} else {
    $ad = $activeDonors | Where-Object { Test-Path "$shake\active\DCS\$_" } | Select-Object -First 1
    if ($ad) {
        Copy-Item "$shake\active\DCS\$ad" "$shake\active\DCS\$unit" -Recurse
        Write-Host "Created your device profile for $unit (from your $ad curves)."
    } else {
        Write-Host "No existing device profile to copy - SimAppPro will create one from the defaults."
    }
}

Write-Host "Starting SimAppPro..."
Start-Process "$sap\SimAppPro.exe"
Write-Host ""
Write-Host "Done! Select DCS on the vibration page - the F-104 tile should now be there." -ForegroundColor Green
Write-Host "To undo the app.asar patch: restore resources\app.asar.bak over app.asar."
