$ErrorActionPreference = 'Stop'
$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'exe'
  url64bit       = 'https://github.com/jeetkapiljain5-max/shadow-wallpaper/releases/download/v1.0.6/Shadow-Wallpaper-Setup-1.0.6.exe'
  checksum64     = 'c0d3dd11ff83937a289335a8dcafb84b7eeabf46c67450c63df36b1347b77ef6'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
  softwareName   = 'Shadow Wallpaper*'
}
Install-ChocolateyPackage @packageArgs
