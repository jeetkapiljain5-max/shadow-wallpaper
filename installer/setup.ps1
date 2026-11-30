# Shadow Wallpaper - finishes the install. The installer runs it (hidden) right after copying the files and shows its
# progress: every line "@@ <percent> <text>" moves the installer's bar. It can also run on its own (from Start, or at the
# first sign-in if the install never got this far).
#  1. a private key shared only by this PC's wallpaper and helper
#  2. Lively Wallpaper (the installer normally put it there already), lets the wallpaper receive mouse + keys
#  3. Apple's SF Pro font: unpacked from Apple's download (the installer downloads it, with -Dmg) or, without it, fetched
#     in the background afterwards (the wallpaper uses similar Windows fonts until then)
#  4. puts the wallpaper in Lively's library and applies it
#  5. starts the helper (it also starts at every sign-in, from the Startup folder)
param([Parameter(Mandatory)] [string]$AppDir, [string]$Dmg, [string]$SevenZipMsi)
$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'
$log = Join-Path $AppDir 'setup-log.txt'
function Say([int]$pct, [string]$m) { try { Add-Content $log ("{0:HH:mm:ss} {1}" -f (Get-Date), $m) } catch {}; Write-Output "@@ $pct $m" }
Say 1 'Getting started'
$wp = Join-Path $AppDir 'wallpaper'; $helper = Join-Path $AppDir 'helper'

# 1. the key
Say 4 'Making a private key for this PC'
$tokFile = Join-Path $helper 'token.txt'
if (-not (Test-Path $tokFile)) {
    $b = New-Object byte[] 16; [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($b)
    Set-Content $tokFile (($b | ForEach-Object { $_.ToString('x2') }) -join '') -Encoding ASCII
}
$token = (Get-Content $tokFile -Raw).Trim()
Set-Content (Join-Path $wp 'launch-config.js') "window.LAUNCH = { url: 'http://localhost:47613/open/', token: '$token' };" -Encoding ASCII

# 2. Lively
function Find-Lively {
    $c = @("$env:ProgramFiles\Lively Wallpaper\Lively.exe", "$env:LOCALAPPDATA\Programs\Lively Wallpaper\Lively.exe", "${env:ProgramFiles(x86)}\Lively Wallpaper\Lively.exe")
    $c += Get-ItemProperty 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue |
          Where-Object { $_.DisplayName -like 'Lively Wallpaper*' -and $_.InstallLocation } | ForEach-Object { Join-Path $_.InstallLocation 'Lively.exe' }
    $c | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
}
$lively = Find-Lively
if (-not $lively) {
    # only when this runs on its own: Lively's installer, straight from its GitHub release. Run with admin rights once,
    # so the .NET Desktop Runtime and Visual C++ it brings along install silently instead of each asking for permission
    try {
        Say 8 'Downloading Lively Wallpaper'
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $exe = Join-Path $env:TEMP 'lively_setup_x86_full_v2210.exe'
        Invoke-WebRequest 'https://github.com/rocksdanister/lively/releases/download/v2.2.1.0/lively_setup_x86_full_v2210.exe' -OutFile $exe -UseBasicParsing
        if ((Get-FileHash $exe).Hash -eq '98F4E96BB8E2C416384EEAF48016EADAEA9DCE8263B8D212052775EBCF2D7E34') {
            Say 12 'Installing Lively Wallpaper'
            Start-Process $exe -ArgumentList '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /ALLUSERS /NOAUTOLAUNCH' -Verb RunAs -Wait
        } else { Say 12 'Lively download was damaged' }
        Remove-Item $exe -Force -ErrorAction SilentlyContinue
        $lively = Find-Lively
    } catch { Say 12 ('Lively Wallpaper could not be installed: ' + $_.Exception.Message) }
}
$lib = Join-Path $env:LOCALAPPDATA 'Lively Wallpaper\Library'
if ($lively) {
    Say 15 'Preparing Lively Wallpaper'
    $settings = Join-Path $env:LOCALAPPDATA 'Lively Wallpaper\Settings.json'
    if (-not (Test-Path $settings)) {                                     # first run: Lively writes its settings (its window stays hidden)
        Start-Process $lively -ArgumentList 'app --showApp false'
        for ($i = 0; $i -lt 40 -and -not (Test-Path $settings); $i++) { Start-Sleep 1; if ($i % 4 -eq 3) { Say (15 + [int]($i / 4)) 'Preparing Lively Wallpaper' } }
        Start-Sleep 2
    }
    if (Test-Path $settings) {
        $j = Get-Content $settings -Raw
        if ($j -match '"WallpaperDir":\s*"([^"]+)"') { $d = $Matches[1] -replace '\\\\', '\'; if (Test-Path $d) { $lib = $d } }
        # the wallpaper needs the mouse and keyboard, and keeps running (music, lyrics) when an app is focused; full-screen apps still pause it
        if ($j -notmatch '"InputForward":\s*2' -or $j -notmatch '"AppFocusPause":\s*1') {
            Say 27 'Letting the wallpaper use the mouse and keyboard'
            Get-Process 'Lively.UI.WinUI', 'Lively' -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
            Copy-Item $settings "$settings.before-shadow" -Force
            Set-Content $settings (($j -replace '"InputForward":\s*\d', '"InputForward": 2') -replace '"AppFocusPause":\s*\d', '"AppFocusPause": 1') -Encoding UTF8
        }
    }
} else { Say 30 'Lively Wallpaper is missing: get it from rocksdanister.com/lively, then open Shadow Wallpaper from Start' }
$inLib = Join-Path $lib 'wallpapers\ShadowWallpaper'

# 3. the font
$fontsOk = Test-Path (Join-Path $wp 'fonts\SFClock.ttf')
if (-not $fontsOk -and $Dmg -and (Test-Path $Dmg)) {
    Say 35 'Unpacking Apple''s SF Pro font'
    $n = 0
    & (Join-Path $helper 'fonts.ps1') -Dest (Join-Path $wp 'fonts') -Dmg $Dmg -SevenZipMsi $SevenZipMsi 6>&1 2>&1 | ForEach-Object {
        $t = "$_".Trim().TrimEnd('.'); if ($t) { $n++; Say ([Math]::Min(76, 36 + 4 * $n)) ($t.Substring(0, 1).ToUpper() + $t.Substring(1)) }
    }
    $fontsOk = Test-Path (Join-Path $wp 'fonts\SFClock.ttf')
}

# 4. into Lively's library, then apply
if ($lively) {
    Say 80 'Adding Shadow to Lively''s library'
    New-Item -ItemType Directory -Force $inLib | Out-Null
    Copy-Item (Join-Path $wp '*') $inLib -Recurse -Force
    Say 86 'Applying the wallpaper'
    if (-not (Get-Process Lively -ErrorAction SilentlyContinue)) { Start-Process $lively -ArgumentList 'app --showApp false'; Start-Sleep 8 }
    & $lively setwp --file $inLib
}

# 5. the helper (Launchpad, music, lyrics)
Say 93 'Starting Launchpad and Now Playing'
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" -ErrorAction SilentlyContinue | Where-Object { $_.CommandLine -match [regex]::Escape($helper) } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
# through the app itself (no window), not a .vbs: many antivirus / firewall suites block Windows Script Host
Start-Process (Join-Path $AppDir 'Shadow Wallpaper.exe') -ArgumentList '--helper' -WorkingDirectory $AppDir

# no font yet (a quiet install, or the download failed): fetch it in the background and re-apply when it's there
if (-not $fontsOk) {
    $fontJob = @"
`$ErrorActionPreference = 'Continue'
& '$helper\fonts.ps1' -Dest '$wp\fonts' *>> '$AppDir\fonts-log.txt'
if ((Test-Path '$wp\fonts\SFClock.ttf') -and '$lively' -and (Test-Path '$inLib')) { Copy-Item '$wp\fonts' '$inLib' -Recurse -Force; & '$lively' setwp --file '$inLib' }
"@
    $fj = Join-Path $AppDir 'get-fonts.ps1'; Set-Content $fj $fontJob -Encoding UTF8
    Start-Process powershell.exe -WindowStyle Hidden -ArgumentList "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$fj`""
}
Say 100 'Shadow Wallpaper is ready'
exit 0
