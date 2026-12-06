; Installer NurIlmu untuk Windows (Inno Setup 6).
; Dipanggil oleh tool\build_windows.ps1 — tidak perlu dijalankan manual.
; Dipasang per pengguna (tanpa hak admin) ke %LOCALAPPDATA%\Programs\NurIlmu.

#ifndef AppVersion
  #define AppVersion "1.0.0"
#endif

[Setup]
AppId={{6B56AE47-CE21-4893-B299-D7457E38A9BE}
AppName=NurIlmu
AppVersion={#AppVersion}
AppVerName=NurIlmu {#AppVersion}
AppPublisher=NurIlmu
DefaultDirName={localappdata}\Programs\NurIlmu
DefaultGroupName=NurIlmu
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
OutputDir=..\..\build\windows\installer
OutputBaseFilename=NurIlmu-Setup-{#AppVersion}
SetupIconFile=..\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\nurilmu.exe
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

[Languages]
Name: "default"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Buat pintasan di desktop"; GroupDescription: "Pintasan:"

[Files]
Source: "..\..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\NurIlmu"; Filename: "{app}\nurilmu.exe"
Name: "{autodesktop}\NurIlmu"; Filename: "{app}\nurilmu.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\nurilmu.exe"; Description: "Jalankan NurIlmu"; Flags: nowait postinstall skipifsilent
