# Takes the phone screenshots for Google Play.
# Connect the phone with USB debugging on, open Quotey in English, in the light theme and run, in the B4A folder:
#   powershell -ExecutionPolicy Bypass -File capture-store.ps1
# If adb is not found, add its path:  -Adb "C:\Android\platform-tools\adb.exe"
# To take only some of them:  -Only 2,3
param([string]$Adb = "", [string]$Only = "")

$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
$out = Join-Path $root "docs\play-store\phone-raw"

if ($Adb -eq "") {
    $found = Get-Command adb -ErrorAction SilentlyContinue
    if ($found) { $Adb = $found.Source }
}
if ($Adb -eq "") {
    $places = @("C:\Android\platform-tools\adb.exe", "C:\Android\SDK\platform-tools\adb.exe", "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe", "$env:ANDROID_HOME\platform-tools\adb.exe")
    foreach ($place in $places) { if (($Adb -eq "") -and (Test-Path $place)) { $Adb = $place } }
}
if (($Adb -eq "") -or -not (Test-Path $Adb)) { Write-Host "adb.exe was not found. Run again with -Adb and its path; scrcpy also has one in its folder." -ForegroundColor Red; exit 1 }

$state = & $Adb get-state
if ("$state".Trim() -ne "device") { Write-Host "Connect one phone and accept the USB debugging request on it." -ForegroundColor Red; exit 1 }

New-Item -ItemType Directory -Force $out | Out-Null

$screens = @(
    @("1-editor", "Editor: Post style, 1:1, Style tab"),
    @("2-highlight", "Highlight tab, with two or three words highlighted"),
    @("3-quote", "Quote style, 4:5, Style tab, with the marker on a word"),
    @("4-code", "Code style, 4:5, Style tab"),
    @("5-guides", "Keep one finger on the card, in the centre, so that the orange lines show; press Enter with the other hand"),
    @("6-background", "Background tab with one of your photos"),
    @("7-posts", "Menu > My posts, with six or more posts"),
    @("8-dark", "Settings > Dark; then the editor with the Poster style")
)
Write-Host "Prepare the app first:" -ForegroundColor Yellow
Write-Host "  1. In Settings, choose English and Light."
Write-Host "  2. Save about six different posts, so that My posts is not empty. Surprise me helps."
Write-Host "  3. Use only your own name and photos, and turn on Do not disturb."
Read-Host "Press Enter when it is ready" | Out-Null
$wanted = @($Only -split "[, ]+" | Where-Object { $_ -ne "" })
foreach ($screen in $screens) {
    if (($wanted.Count -gt 0) -and ($wanted -notcontains $screen[0].Substring(0, 1))) { continue }
    $answer = Read-Host "Show on the phone: $($screen[1]). Press Enter to take it, or S to skip"
    if ($answer -eq "s") { continue }
    & $Adb shell screencap -p /sdcard/quotey-shot.png
    & $Adb pull /sdcard/quotey-shot.png (Join-Path $out "$($screen[0]).png") | Out-Null
    Write-Host "  saved $($screen[0]).png" -ForegroundColor Green
}
& $Adb shell rm -f /sdcard/quotey-shot.png
Write-Host "Done: $out"
