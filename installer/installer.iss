; Windows installer for Kol HaShiurim
#ifndef MyAppVersion
  #error Pass /DMyAppVersion with the version from src/pubspec.yaml
#endif

#ifndef MyAppOutputDir
  #define MyAppOutputDir "."
#endif

[Setup]
AppName=קול השיעורים
AppVerName=קול השיעורים {#MyAppVersion}
AppVersion={#MyAppVersion}
AppPublisher=זה קל
AppPublisherURL=https://nhlocal.github.io/?utm_source=kol_hashiurim&utm_medium=installer&utm_campaign=developer_credit
AppSupportURL=https://github.com/yom-chadash/KolHaShiurim
AppUpdatesURL=https://github.com/yom-chadash/KolHaShiurim/releases
SetupIconFile="..\src\assets\icons\app_icon.ico"
InfoBeforeFile=Readme.txt
LicenseFile=..\LICENSE
DefaultDirName={autopf}\Kol HaShiurim
DefaultGroupName=קול השיעורים
OutputDir={#MyAppOutputDir}
OutputBaseFilename=KolHaShiurimSetup
Compression=lzma
SolidCompression=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=admin

[Languages]
Name: "he"; MessagesFile: "compiler:Languages\Hebrew.isl"

[Tasks]
Name: "startmenuicon"; Description: "צור קיצור דרך בתפריט ההתחלה"
Name: "desktopicon"; Description: "צור קיצור דרך על שולחן העבודה"

[Files]
Source: "..\src\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Excludes: "LICENSE,THIRD_PARTY_NOTICES.md,README.md,docs\*"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\LICENSE"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\THIRD_PARTY_NOTICES.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\docs\מדריך שימוש.md"; DestDir: "{app}\docs"; Flags: ignoreversion

[Icons]
Name: "{group}\קול השיעורים - העלאה"; Filename: "{app}\kol_hashiurim.exe"; WorkingDir: "{app}"; Tasks: startmenuicon
Name: "{group}\קול השיעורים - ניהול"; Filename: "{app}\kol_hashiurim_admin.exe"; WorkingDir: "{app}"; Tasks: startmenuicon
Name: "{commondesktop}\קול השיעורים - העלאה"; Filename: "{app}\kol_hashiurim.exe"; WorkingDir: "{app}"; Tasks: desktopicon

[InstallDelete]
Type: files; Name: "{commonstartup}\קול השיעורים.lnk"

[Run]
Filename: "{app}\kol_hashiurim_admin.exe"; Description: "הגדר את קול השיעורים עכשיו"; Flags: nowait postinstall skipifsilent
