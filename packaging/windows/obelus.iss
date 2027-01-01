; Built by packaging/build-windows.ps1, which gives Version and Arch.
#define Program "obelus-app.exe"
#define Home "https://github.com/toneyavuz/obelus"

[Setup]
AppId={{6B0C6E0B-5C0E-4B52-9E0B-0B1F7A3D3C51}
AppName=Obelus
AppVersion={#Version}
AppVerName=Obelus {#Version}
AppPublisher=toneyavuz
AppPublisherURL={#Home}
AppSupportURL={#Home}/issues
DefaultDirName={autopf}\Obelus
DisableProgramGroupPage=yes
DisableDirPage=auto
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=commandline dialog
#if Arch == "arm64"
ArchitecturesAllowed=arm64
ArchitecturesInstallIn64BitMode=arm64
#else
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
#endif
MinVersion=10.0.17763
ChangesEnvironment=yes
CloseApplications=yes
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
SetupIconFile=..\..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#Program}
OutputDir=..\..\build\release
OutputBaseFilename=Obelus-{#Version}-windows-{#Arch}-setup

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"
Name: "tr"; MessagesFile: "compiler:Languages\Turkish.isl"

[CustomMessages]
en.AddToPath=Add the "obelus" command to PATH
tr.AddToPath="obelus" komutunu PATH'e ekle
en.FolderMenu=Add "Open with Obelus" to the menu of folders
tr.FolderMenu=Klasörlerin menüsüne "Obelus ile aç" ekle
en.OpenWith=Open with Obelus
tr.OpenWith=Obelus ile aç

[Tasks]
Name: "addtopath"; Description: "{cm:AddToPath}"
Name: "foldermenu"; Description: "{cm:FolderMenu}"
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; Flags: unchecked

[Files]
Source: "..\..\build\windows-stage\Obelus\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\Obelus"; Filename: "{app}\{#Program}"
Name: "{autodesktop}\Obelus"; Filename: "{app}\{#Program}"; Tasks: desktopicon

[Registry]
Root: HKA; Subkey: "Software\Classes\Directory\shell\Obelus"; ValueType: string; ValueData: "{cm:OpenWith}"; Flags: uninsdeletekey; Tasks: foldermenu
Root: HKA; Subkey: "Software\Classes\Directory\shell\Obelus"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#Program}"; Tasks: foldermenu
Root: HKA; Subkey: "Software\Classes\Directory\shell\Obelus\command"; ValueType: string; ValueData: """{app}\{#Program}"" ""%V"""; Tasks: foldermenu

[Run]
Filename: "{app}\{#Program}"; Description: "{cm:LaunchProgram,Obelus}"; Flags: nowait postinstall skipifsilent

[Code]
function EnvironmentKey: string;
begin
  if IsAdminInstallMode then
    Result := 'SYSTEM\CurrentControlSet\Control\Session Manager\Environment'
  else
    Result := 'Environment';
end;

function CurrentPath: string;
begin
  if not RegQueryStringValue(HKA, EnvironmentKey, 'Path', Result) then
    Result := '';
end;

function CommandFolder: string;
begin
  Result := ExpandConstant('{app}\bin');
end;

procedure AddToPath;
var
  Path: string;
begin
  Path := CurrentPath;
  if Pos(';' + Uppercase(CommandFolder) + ';', ';' + Uppercase(Path) + ';') > 0 then
    exit;
  if (Path <> '') and (Path[Length(Path)] <> ';') then
    Path := Path + ';';
  RegWriteExpandStringValue(HKA, EnvironmentKey, 'Path', Path + CommandFolder);
end;

procedure RemoveFromPath;
var
  Path: string;
  Start: Integer;
begin
  Path := ';' + CurrentPath + ';';
  Start := Pos(';' + Uppercase(CommandFolder) + ';', Uppercase(Path));
  if Start = 0 then
    exit;
  Delete(Path, Start, Length(CommandFolder) + 1);
  RegWriteExpandStringValue(HKA, EnvironmentKey, 'Path', Copy(Path, 2, Length(Path) - 2));
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if (CurStep = ssPostInstall) and WizardIsTaskSelected('addtopath') then
    AddToPath;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usPostUninstall then
    RemoveFromPath;
end;
