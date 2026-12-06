#define NamaAplikasi "Keukie"
#define VersiAplikasi "1.0.0"
#define Penerbit "Keukie"
#define FolderBuild "..\keukie_app\build\windows\x64\runner\Release"

[Setup]
AppId={{8F3A5C21-7B4D-4E96-A1C8-2D5F9E6B4A73}
AppName={#NamaAplikasi}
AppVersion={#VersiAplikasi}
AppVerName={#NamaAplikasi} {#VersiAplikasi}
AppPublisher={#Penerbit}
DefaultDirName={autopf}\{#NamaAplikasi}
DefaultGroupName={#NamaAplikasi}
DisableProgramGroupPage=yes
OutputDir=..\public\unduhan
OutputBaseFilename=keukie-setup
SetupIconFile=..\keukie_app\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\keukie.exe
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog

[Languages]
Name: "indonesia"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Buat shortcut di Desktop"; GroupDescription: "Shortcut:"; Flags: unchecked

[Files]
Source: "{#FolderBuild}\keukie.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#FolderBuild}\*.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#FolderBuild}\data\*"; DestDir: "{app}\data"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#NamaAplikasi}"; Filename: "{app}\keukie.exe"
Name: "{group}\Uninstall {#NamaAplikasi}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#NamaAplikasi}"; Filename: "{app}\keukie.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\keukie.exe"; Description: "Jalankan {#NamaAplikasi}"; Flags: nowait postinstall skipifsilent
