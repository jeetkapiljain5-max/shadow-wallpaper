$ErrorActionPreference = 'Stop'
$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'exe'
  url64bit       = 'https://github.com/jeetkapiljain5-max/shadow-wallpaper/releases/download/v1.0.8/Shadow-Wallpaper-Setup-1.0.8.exe'
  checksum64     = 'a4cb5204cdc755e80687795cf3d555301292074d007fcd1a05fbc182880b0e30'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
  softwareName   = 'Shadow Wallpaper*'
}
Install-ChocolateyPackage @packageArgs
