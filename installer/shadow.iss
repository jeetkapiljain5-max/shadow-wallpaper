; Shadow Wallpaper - Inno Setup script. Build: installer\build.ps1 (Inno Setup 6.5 or newer; output in dist\)
; Per-user install (no admin), silent-friendly for winget: /VERYSILENT /SUPPRESSMSGBOXES /NORESTART
; One click: the installer copies the files and then does the whole set-up itself, with a progress bar for every step:
;   Lively Wallpaper (downloaded and installed if it's missing - with the .NET and Visual C++ runtimes it needs, under one
;   Windows permission prompt), WebView2 if missing, Apple's SF Pro font, then the wallpaper and the helper.
; A silent install does the same without windows, except the 220 MB font, which then comes in the background.
#define AppVer "1.0.6"
#ifndef Publisher
  #define Publisher "Shadow Wallpaper"
#endif
#ifndef RepoUrl
  #define RepoUrl "https://github.com/"
#endif

[Setup]
AppId={{8C2F2B1E-5A7D-4E8B-9C61-2D7B3F0A9E41}
AppName=Shadow Wallpaper
AppVersion={#AppVer}
AppVerName=Shadow Wallpaper {#AppVer}
AppPublisher={#Publisher}
AppPublisherURL={#RepoUrl}
AppSupportURL={#RepoUrl}/issues
AppUpdatesURL={#RepoUrl}/releases
DefaultDirName={localappdata}\Programs\Shadow Wallpaper
PrivilegesRequired=lowest
DisableProgramGroupPage=yes
DisableDirPage=yes
DisableReadyPage=yes
DisableWelcomePage=yes
OutputDir=..\dist
OutputBaseFilename=Shadow-Wallpaper-Setup-{#AppVer}
SetupIconFile=shadow.ico
UninstallDisplayIcon={app}\Shadow Wallpaper.exe
UninstallDisplayName=Shadow Wallpaper
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
CloseApplications=no
SetupLogging=yes

[Messages]
ReadyLabel1=Shadow Wallpaper is ready to install.
ReadyLabel2b=Click Install. Shadow then sets itself up: it downloads what it needs (Lively Wallpaper and Apple's SF Pro font, if they're missing) and shows each step here. It takes a few minutes, mostly downloading.
FinishedHeadingLabel=Shadow Wallpaper is ready
FinishedLabelNoIcons=Have a look at your desktop. Press the Windows key for Launchpad, scroll down over the desktop for Now Playing, and play some music.
FinishedLabel=Have a look at your desktop. Press the Windows key for Launchpad, scroll down over the desktop for Now Playing, and play some music.

[Files]
Source: "..\wallpaper\*"; DestDir: "{app}\wallpaper"; Flags: recursesubdirs ignoreversion
Source: "..\helper\*"; DestDir: "{app}\helper"; Flags: recursesubdirs ignoreversion
Source: "setup.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "update.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "uninstall.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "shadow.ico"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\LICENSE"; DestDir: "{app}"; DestName: "LICENSE.txt"; Flags: ignoreversion
Source: "..\THIRD-PARTY-NOTICES.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "bin\Shadow Wallpaper.exe"; DestDir: "{app}"; Flags: ignoreversion

[InstallDelete]
; left over from 1.0.3 and older (the helper is no longer started through Windows Script Host)
Type: files; Name: "{app}\helper\start-helper.vbs"

[Icons]
; the helper (Launchpad, lyrics, music) and the updater start at every sign-in
Name: "{userstartup}\Shadow Wallpaper"; Filename: "{app}\Shadow Wallpaper.exe"; Parameters: "--helper"; WorkingDir: "{app}"
Name: "{userprograms}\Shadow Wallpaper"; Filename: "{app}\Shadow Wallpaper.exe"; WorkingDir: "{app}"; Comment: "Set up or re-apply Shadow Wallpaper"

[UninstallRun]
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File ""{app}\uninstall.ps1"" -AppDir ""{app}"""; Flags: runhidden waituntilterminated; RunOnceId: "ShadowCleanup"

[UninstallDelete]
; the key, your layout, usage, sign-in and downloaded fonts live next to the app: remove them too
Type: filesandordirs; Name: "{app}"

[Code]
const
  LivelyUrl  = 'https://github.com/rocksdanister/lively/releases/download/v2.2.1.0/lively_setup_x86_full_v2210.exe';
  LivelySha  = '98f4e96bb8e2c416384eeaf48016eadaea9dce8263b8d212052775ebcf2d7e34';
  ZipUrl     = 'https://www.7-zip.org/a/7z2501-x64.msi';
  ZipSha     = 'e7eb0b7ed5efa4e087b7b17f191797f7af5b7f442d1290c66f3a21777005ef57';
  FontUrl    = 'https://devimages-cdn.apple.com/design/resources/download/SF-Pro.dmg';
  WebViewUrl = 'https://go.microsoft.com/fwlink/p/?LinkId=2124703';
  WebViewKey = 'SOFTWARE\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}';

var
  DlWhat: String;

{ ---------- the progress page: the installer's own bar and two lines of text ---------- }
procedure Say(const Title, Detail: String);
begin
  WizardForm.StatusLabel.Caption := Title;
  WizardForm.FilenameLabel.Caption := Detail;
  Log(Title + ' ' + Detail);
end;

procedure Bar(Pct: Integer);
begin
  if Pct < 0 then Pct := 0;
  if Pct > 100 then Pct := 100;
  WizardForm.ProgressGauge.Style := npbstNormal;
  WizardForm.ProgressGauge.Min := 0;
  WizardForm.ProgressGauge.Max := 100;
  WizardForm.ProgressGauge.Position := Pct;
end;

procedure Spin;
begin
  WizardForm.ProgressGauge.Style := npbstMarquee;
end;

function MB(const B: Int64): String;
begin
  Result := IntToStr(Integer(B div 1048576));
end;

function OnDownload(const Url, FileName: String; const Progress, ProgressMax: Int64): Boolean;
begin
  if ProgressMax > 0 then begin
    Bar(Integer(Progress * 100 div ProgressMax));
    WizardForm.FilenameLabel.Caption := DlWhat + ': ' + MB(Progress) + ' of ' + MB(ProgressMax) + ' MB';
  end else
    WizardForm.FilenameLabel.Caption := DlWhat + ': ' + MB(Progress) + ' MB';
  Result := True;
end;

// downloads into the temporary folder with a bar; False (and a log line) if it failed - nothing here may stop the install
function Fetch(const Title, What, Url, Name, Sha: String): Boolean;
begin
  Say(Title, 'Connecting...');
  Bar(0);
  DlWhat := What;
  try
    DownloadTemporaryFile(Url, Name, Sha, @OnDownload);
    Result := True;
  except
    Log('download failed: ' + GetExceptionMessage);
    Result := False;
  end;
end;

{ ---------- what's already on this PC ---------- }
function LivelyExe: String;
var
  P: String;
begin
  Result := '';
  if FileExists(ExpandConstant('{commonpf64}\Lively Wallpaper\Lively.exe')) then Result := ExpandConstant('{commonpf64}\Lively Wallpaper\Lively.exe')
  else if FileExists(ExpandConstant('{localappdata}\Programs\Lively Wallpaper\Lively.exe')) then Result := ExpandConstant('{localappdata}\Programs\Lively Wallpaper\Lively.exe')
  else if FileExists(ExpandConstant('{commonpf32}\Lively Wallpaper\Lively.exe')) then Result := ExpandConstant('{commonpf32}\Lively Wallpaper\Lively.exe')
  else if RegQueryStringValue(HKLM64, 'Software\Microsoft\Windows\CurrentVersion\Uninstall\{E3E43E1B-DEC8-44BF-84A6-243DBA3F2CB1}}_is1', 'InstallLocation', P) and FileExists(AddBackslash(P) + 'Lively.exe') then Result := AddBackslash(P) + 'Lively.exe'
  else if RegQueryStringValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Uninstall\{E3E43E1B-DEC8-44BF-84A6-243DBA3F2CB1}}_is1', 'InstallLocation', P) and FileExists(AddBackslash(P) + 'Lively.exe') then Result := AddBackslash(P) + 'Lively.exe';
end;

function HasDir(const Pattern: String): Boolean;
var
  F: TFindRec;
begin
  Result := FindFirst(Pattern, F);
  if Result then FindClose(F);
end;

{ the .NET Desktop Runtime major version Lively asks for (its runtimeconfig.json), or '' if it can't tell }
function LivelyNetMajor(const Exe: String): String;
var
  J: AnsiString;
  S: String;
  I: Integer;
begin
  Result := '';
  if not LoadStringFromFile(ChangeFileExt(Exe, '.runtimeconfig.json'), J) then Exit;
  S := String(J);
  I := Pos('"Microsoft.WindowsDesktop.App"', S);
  if I = 0 then Exit;
  S := Copy(S, I, 200);
  I := Pos('"version"', S);
  if I = 0 then Exit;
  S := Copy(S, I + 9, 40);
  I := Pos('"', S);
  if I = 0 then Exit;
  S := Copy(S, I + 1, 40);
  I := Pos('.', S);
  if I > 1 then Result := Copy(S, 1, I - 1);
end;

function HasDesktopRuntime(const Major: String): Boolean;
begin
  Result := HasDir(ExpandConstant('{commonpf64}\dotnet\shared\Microsoft.WindowsDesktop.App\') + Major + '.*')
         or HasDir(ExpandConstant('{commonpf32}\dotnet\shared\Microsoft.WindowsDesktop.App\') + Major + '.*');
end;

function HasVCRedist: Boolean;
var
  V: Cardinal;
begin
  Result := RegQueryDWordValue(HKLM64, 'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64', 'Installed', V) and (V = 1);
end;

function HasWebView2: Boolean;
var
  V: String;
begin
  Result := (RegQueryStringValue(HKLM32, WebViewKey, 'pv', V) and (V <> '') and (V <> '0.0.0.0'))
         or (RegQueryStringValue(HKCU, WebViewKey, 'pv', V) and (V <> '') and (V <> '0.0.0.0'));
end;

{ ---------- Lively Wallpaper, with what it needs ---------- }
procedure EnsureLively;
var
  Exe, Major, Params: String;
  Code: Integer;
  Ok: Boolean;
begin
  Exe := LivelyExe;
  Major := '9';                                   { Lively 2.2 runs on .NET 9 }
  if Exe <> '' then begin
    Major := LivelyNetMajor(Exe);
    if Major = '' then Major := '9';
  end;
  if (Exe <> '') and HasDesktopRuntime(Major) and HasVCRedist then begin
    Log('Lively and its runtimes are here: ' + Exe);
    Exit;
  end;
  if Exe = '' then Log('Lively is missing') else Log('Lively is missing a runtime (.NET ' + Major + ' desktop or Visual C++)');
  if not Fetch('Downloading Lively Wallpaper (the wallpaper engine Shadow runs on)', 'Lively Wallpaper', LivelyUrl, 'lively-setup.exe', LivelySha) then begin
    Say('Lively Wallpaper could not be downloaded', 'Shadow will set it up later');
    Exit;
  end;
  { Lively's installer brings the .NET Desktop Runtime and Visual C++ along. Run with admin rights once, they install
    silently inside it - instead of each popping up its own permission prompt }
  Params := '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /NOAUTOLAUNCH';
  if Pos(LowerCase(ExpandConstant('{localappdata}')), LowerCase(Exe)) = 1 then Params := Params + ' /CURRENTUSER' else Params := Params + ' /ALLUSERS';
  repeat
    Say('Installing Lively Wallpaper, with the .NET and Visual C++ runtimes it needs', 'Windows asks for permission once - click Yes');
    Spin;
    Ok := ShellExec('runas', ExpandConstant('{tmp}\lively-setup.exe'), Params, '', SW_HIDE, ewWaitUntilTerminated, Code);
    Log('Lively setup: ' + IntToStr(Code));
    if Ok or WizardSilent then Break;
  until SuppressibleMsgBox('Shadow Wallpaper runs on Lively Wallpaper, and Windows needs your permission once to install it.' + #13#10#13#10 + 'Try again?',
                           mbConfirmation, MB_YESNO, IDNO) <> IDYES;
  Bar(100);
end;

procedure EnsureWebView2;
var
  Code: Integer;
begin
  if HasWebView2 then Exit;
  if not Fetch('Downloading Microsoft Edge WebView2 (shows the wallpaper)', 'WebView2', WebViewUrl, 'webview2-setup.exe', '') then Exit;
  Say('Installing Microsoft Edge WebView2', 'This takes a minute');
  Spin;
  Exec(ExpandConstant('{tmp}\webview2-setup.exe'), '/silent /install', '', SW_HIDE, ewWaitUntilTerminated, Code);
  Log('WebView2 setup: ' + IntToStr(Code));
  Bar(100);
end;

{ ---------- the rest: setup.ps1, its "@@ <percent> <text>" lines drive the bar ---------- }
procedure OnSetupLine(const S: String; const Error, FirstLine: Boolean);
var
  T: String;
  I: Integer;
begin
  if Error then begin Log('setup output: ' + S); Exit; end;
  Log('setup: ' + S);
  T := Trim(S);
  if Copy(T, 1, 3) <> '@@ ' then Exit;
  T := Copy(T, 4, Length(T));
  I := Pos(' ', T);
  if I = 0 then Exit;
  Bar(StrToIntDef(Copy(T, 1, I - 1), WizardForm.ProgressGauge.Position));
  WizardForm.FilenameLabel.Caption := Copy(T, I + 1, Length(T));
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  Code: Integer;
  Extra: String;
begin
  if CurStep <> ssPostInstall then Exit;
  EnsureLively;
  EnsureWebView2;
  Extra := '';
  { Apple's font (about 220 MB) - shown here with its own bar; a silent install fetches it in the background instead }
  if not WizardSilent and not FileExists(ExpandConstant('{app}\wallpaper\fonts\SFClock.ttf')) then begin
    if not FileExists(ExpandConstant('{commonpf64}\7-Zip\7z.exe')) then
      if Fetch('Downloading 7-Zip (to open Apple''s font download)', '7-Zip', ZipUrl, '7z.msi', ZipSha) then
        Extra := ' -SevenZipMsi "' + ExpandConstant('{tmp}\7z.msi') + '"';
    if Fetch('Downloading the SF Pro font from Apple', 'SF Pro', FontUrl, 'SF-Pro.dmg', '') then
      Extra := Extra + ' -Dmg "' + ExpandConstant('{tmp}\SF-Pro.dmg') + '"';
  end;
  Say('Setting up Shadow Wallpaper', 'Getting started');
  Bar(0);
  try
    ExecAndLogOutput(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'),
      '-NoProfile -ExecutionPolicy Bypass -File "' + ExpandConstant('{app}\setup.ps1') + '" -AppDir "' + ExpandConstant('{app}') + '"' + Extra,
      ExpandConstant('{app}'), SW_HIDE, ewWaitUntilTerminated, Code, @OnSetupLine);
    Log('setup exit: ' + IntToStr(Code));
  except
    Log('setup failed to start: ' + GetExceptionMessage);
  end;
  Bar(100);
end;
