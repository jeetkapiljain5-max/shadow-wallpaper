$ErrorActionPreference = 'Stop'
$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'exe'
  url64bit       = 'https://github.com/jeetkapiljain5-max/shadow-wallpaper/releases/download/v1.0.9/Shadow-Wallpaper-Setup-1.0.9.exe'
  checksum64     = '03e5af8644b7dbcbfe62080da727f52ab101a43a24913bb347de0e4c0b2ee0b4'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
  softwareName   = 'Shadow Wallpaper*'
}
Install-ChocolateyPackage @packageArgs
