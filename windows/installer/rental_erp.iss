; Rental ERP — Single 64-bit Windows Setup Installer (Inno Setup 6+)
; Build after `flutter build windows --release`:
;   iscc /DMyAppVersion=3.5.0 windows\installer\rental_erp.iss

#ifndef MyAppVersion
  #define MyAppVersion "3.5.0"
#endif

#define MyAppName "Rental ERP"
#define MyAppPublisher "wjust4435"
#define MyAppURL "https://rental-manager-ab0a02.gitlab.io/"
#define MyAppExeName "rental_inventory.exe"
#define BuildDir "..\..\build\windows\x64\runner\Release"

[Setup]
AppId={{8D6E4A5C-4D3E-4C1B-9F2A-7C8A9E5B2D41}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL=https://github.com/wjust4435/rental_manager/issues
AppUpdatesURL=https://github.com/wjust4435/rental_manager/releases
DefaultDirName={autopf}\{#MyAppName}
DisableProgramGroupPage=yes
LicenseFile=..\..\LICENSE
OutputDir=..\..\build\windows\installer
OutputBaseFilename=Rental_ERP_v{#MyAppVersion}_Windows_x64_Setup
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
SetupIconFile=..\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
PrivilegesRequiredOverridesAllowed=dialog

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "{#BuildDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent
