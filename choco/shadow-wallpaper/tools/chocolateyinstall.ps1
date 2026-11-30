$ErrorActionPreference = 'Stop'
$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'exe'
  url64bit       = 'https://github.com/jeetkapiljain5-max/shadow-wallpaper/releases/download/v1.0.4/Shadow-Wallpaper-Setup-1.0.4.exe'
  checksum64     = '632191b068a03877eb2cb78783f393bcffba301d862c612a035533a25c9d7189'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
  softwareName   = 'Shadow Wallpaper*'
}
Install-ChocolateyPackage @packageArgs
