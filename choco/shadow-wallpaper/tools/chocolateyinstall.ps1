$ErrorActionPreference = 'Stop'
$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'exe'
  url64bit       = 'https://github.com/jeetkapiljain5-max/shadow-wallpaper/releases/download/v1.0.5/Shadow-Wallpaper-Setup-1.0.5.exe'
  checksum64     = 'cba791eb19e8e20588f69be837c0fea6679d8509e2c31eaabbcb42d6c79ff45e'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
  softwareName   = 'Shadow Wallpaper*'
}
Install-ChocolateyPackage @packageArgs
