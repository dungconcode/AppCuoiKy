param([string]$Avd = 'Pixel_7')
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)
$flutter = Get-Command flutter.bat -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty Source
if (!$flutter) {
    $flutter = 'E:\Tool\flutter\bin\flutter.bat'
}
if (!(Test-Path $flutter)) { throw 'Flutter SDK missing. Add flutter/bin to PATH.' }
$sdk = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } else { Join-Path $env:LOCALAPPDATA 'Android\Sdk' }
$env:ANDROID_HOME = $sdk
if (Test-Path 'E:\App\jbr\bin\java.exe') { $env:JAVA_HOME = 'E:\App\jbr' }
$adb = Join-Path $sdk 'platform-tools\adb.exe'
$emulator = Join-Path $sdk 'emulator\emulator.exe'
function Find-Emulator {
    foreach ($line in (& $adb devices)) {
        if ($line -match '^(emulator-\d+)\s+device$') {
            $serial = $Matches[1]
            if ((& $adb -s $serial emu avd name 2>$null) -contains $Avd) { return $serial }
        }
    }
}
$serial = Find-Emulator
if (!$serial) {
    if ((& $emulator -list-avds) -notcontains $Avd) { throw "Missing Android AVD: $Avd" }
    Write-Host "Starting $Avd..."
    Start-Process $emulator -ArgumentList @('-avd', $Avd, '-no-snapshot-load')
}
$deadline = (Get-Date).AddMinutes(5)
do {
    if (!$serial) { $serial = Find-Emulator }
    if ($serial -and ((& $adb -s $serial shell getprop sys.boot_completed) -join '').Trim() -eq '1') { break }
    if ((Get-Date) -gt $deadline) { throw "Timed out waiting for $Avd" }
    Start-Sleep -Seconds 2
} while ($true)
& $adb -s $serial shell wm dismiss-keyguard
Write-Host "Starting Midnight Checkout on $Avd ($serial)..."
& $flutter run --debug --no-resident -d $serial -t lib/main.dart
exit $LASTEXITCODE
