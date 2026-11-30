$ErrorActionPreference = 'Stop'
[array]$key = Get-UninstallRegistryKey -SoftwareName 'Shadow Wallpaper*'
foreach ($k in $key) {
  Uninstall-ChocolateyPackage -PackageName $env:ChocolateyPackageName -FileType 'exe' `
    -SilentArgs '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -File ($k.UninstallString -replace '"', '') -ValidExitCodes @(0)
}
