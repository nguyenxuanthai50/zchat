; Inno Setup 6 installer script for ZChat (Windows x64 user-level install — zero UAC required)
; Installed into %LOCALAPPDATA%\Programs\ZChat so the built-in Rust auto-updater can swap binaries
; seamlessly without Administrator elevation prompts.

#ifndef MyAppVersion
  #define MyAppVersion "1.0.0"
#endif

[Setup]
AppId={{589BEE6B-0F64-4316-BE9B-0E31F50EA5D0}
AppName=ZChat
AppVersion={#MyAppVersion}
AppVerName=ZChat {#MyAppVersion}
AppPublisher=ZChat Contributors
AppPublisherURL=https://github.com/nguyenxuanthai50/zchat
AppSupportURL=https://github.com/nguyenxuanthai50/zchat/issues
AppUpdatesURL=https://github.com/nguyenxuanthai50/zchat/releases
DefaultDirName={autopf}\ZChat
DefaultGroupName=ZChat
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\..\dist
OutputBaseFilename=ZChat-Setup-x64
SetupIconFile=..\..\assets\zchat.ico
UninstallDisplayIcon={app}\zchat.exe
UninstallDisplayName=ZChat
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "..\..\target\release\zchat.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\assets\zchat.ico"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\assets\zchat.png"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\dist\zchat-windows-x64\bin\ffmpeg.exe"; DestDir: "{app}\bin"; Flags: ignoreversion
Source: "..\..\dist\zchat-windows-x64\bin\ffprobe.exe"; DestDir: "{app}\bin"; Flags: ignoreversion
Source: "..\..\dist\zchat-windows-x64\bin\FFMPEG-LICENSE.txt"; DestDir: "{app}\bin"; Flags: ignoreversion skipifsourcedoesntexist

[Icons]
Name: "{autoprograms}\ZChat"; Filename: "{app}\zchat.exe"; IconFilename: "{app}\zchat.ico"; AppUserModelID: "me.zchat.desktop"
Name: "{autodesktop}\ZChat"; Filename: "{app}\zchat.exe"; IconFilename: "{app}\zchat.ico"; AppUserModelID: "me.zchat.desktop"; Tasks: desktopicon

[Registry]
Root: HKCU; Subkey: "Software\Classes\AppUserModelId\me.zchat.desktop"; ValueType: string; ValueName: "DisplayName"; ValueData: "ZChat"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\AppUserModelId\me.zchat.desktop"; ValueType: string; ValueName: "IconUri"; ValueData: "{app}\zchat.png"; Flags: uninsdeletekey

[Run]
Filename: "{app}\zchat.exe"; Description: "{cm:LaunchProgram,ZChat}"; Flags: nowait postinstall skipifsilent runasoriginaluser
