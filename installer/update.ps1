# Shadow Wallpaper - keeps itself up to date. Started hidden at every sign-in (by "Shadow Wallpaper.exe --helper").
# Two minutes after sign-in, then every 12 hours: asks GitHub for the latest release. If it is newer than this copy, it
# downloads the installer, checks it against the SHA-256 fingerprint GitHub publishes for it, and runs it silently
# (Shadow installs for your user only, so no admin prompt). The installer sets everything up again by itself.
# To turn this off, create an empty file named no-auto-update.txt next to this script.
param([string]$AppDir = $PSScriptRoot)
$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'
$log = Join-Path $AppDir 'update-log.txt'
function Say([string]$m) { try { Add-Content $log ("{0:yyyy-MM-dd HH:mm} {1}" -f (Get-Date), $m) } catch {} }
$created = $false; $one = New-Object System.Threading.Mutex($true, 'Local\ShadowWallpaperUpdater', [ref]$created)
if (-not $created) { exit 0 }                                             # already running
Start-Sleep 120                                                           # let the PC settle after sign-in
while ($true) {
    if (Test-Path (Join-Path $AppDir 'no-auto-update.txt')) { exit 0 }
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $mine = [version](Get-Item (Join-Path $AppDir 'Shadow Wallpaper.exe')).VersionInfo.ProductVersion
        $rel = Invoke-RestMethod 'https://api.github.com/repos/jeetkapiljain5-max/shadow-wallpaper/releases/latest' -UseBasicParsing -Headers @{ 'User-Agent' = 'ShadowWallpaper-Updater' }
        $new = [version]($rel.tag_name.TrimStart('v'))
        if ($new -gt $mine) {
            $a = $rel.assets | Where-Object { $_.name -match '^Shadow-Wallpaper-Setup-[\d.]+\.exe$' } | Select-Object -First 1
            if ($a -and "$($a.digest)" -match '^sha256:([0-9a-fA-F]{64})$') {
                $want = $Matches[1].ToUpper()
                $exe = Join-Path $env:TEMP $a.name
                Invoke-WebRequest $a.browser_download_url -OutFile $exe -UseBasicParsing
                if ((Get-FileHash $exe -Algorithm SHA256).Hash -eq $want) {
                    Say "updating $mine -> $new"
                    Start-Process $exe -ArgumentList '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART'
                    exit 0                                                # the new version starts its own updater at the next sign-in
                }
                Say "the $new download didn't match its fingerprint - skipped"; Remove-Item $exe -Force -ErrorAction SilentlyContinue
            }
        }
    } catch { Say ('update check failed: ' + $_.Exception.Message) }
    Start-Sleep (12 * 3600)
}
