#define FullVersion GetVersionNumbersString(AddBackslash(SourcePath) + "input\XiphLoad.exe")
#define ReleaseVersion Copy(FullVersion, 1, Len(FullVersion) - 2)

[Setup]
AppId={{8E3C6B42-9D14-4F5A-B8A2-4C1D9E7A2026}
AppName=XiphLoad
AppVersion={#ReleaseVersion}
AppPublisher=XiphLoad Contributors
AppPublisherURL=https://github.com/aditya-del-ctrl/XiphLoad
DefaultDirName={localappdata}\Programs\XiphLoad
DefaultGroupName=XiphLoad
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=output
OutputBaseFilename=XiphLoad-Setup-{#ReleaseVersion}-x64
SetupIconFile=icon.ico
UninstallDisplayIcon={app}\XiphLoad.exe
Compression=lzma2/fast
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes
RestartApplications=no
VersionInfoVersion={#FullVersion}
VersionInfoProductName=XiphLoad
VersionInfoProductVersion={#FullVersion}
VersionInfoProductTextVersion={#FullVersion}
VersionInfoTextVersion={#FullVersion}
#ifdef WithSignedUninstaller
SignedUninstaller=yes
SignedUninstallerDir=uninstaller
#endif
VersionInfoCompany=XiphLoad Contributors
VersionInfoDescription=XiphLoad Setup
DisableWelcomePage=no

[Messages]
WelcomeLabel2=This installs XiphLoad {#ReleaseVersion} and the optional browser extension files for your Windows account.%n%nTo connect your browser, follow the guide after setup. You decide whether to enable the extension and its startup popup.%n%nPlease close XiphLoad before continuing.

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Shortcuts"
Name: "autostart"; Description: "Start XiphLoad in the tray when I sign in to Windows"; GroupDescription: "Startup"; Flags: unchecked

[Files]
Source: "input\XiphLoad.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "LICENSE"; DestDir: "{app}"; Flags: ignoreversion
Source: "LICENSES.html"; DestDir: "{app}"; Flags: ignoreversion
Source: "PRIVACY.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "connect.html"; DestDir: "{app}"; Flags: ignoreversion
Source: "browser_extension\manifest.json"; DestDir: "{app}\browser_extension"; Flags: ignoreversion
Source: "browser_extension\content.js"; DestDir: "{app}\browser_extension"; Flags: ignoreversion
Source: "browser_extension\popup.html"; DestDir: "{app}\browser_extension"; Flags: ignoreversion
Source: "browser_extension\popup.js"; DestDir: "{app}\browser_extension"; Flags: ignoreversion
Source: "browser_extension\service-worker.js"; DestDir: "{app}\browser_extension"; Flags: ignoreversion

[Icons]
Name: "{group}\XiphLoad"; Filename: "{app}\XiphLoad.exe"
Name: "{group}\Connect your browser"; Filename: "{app}\connect.html"
Name: "{group}\Browser extension folder"; Filename: "{app}\browser_extension"
Name: "{group}\Uninstall XiphLoad"; Filename: "{uninstallexe}"
Name: "{userdesktop}\XiphLoad"; Filename: "{app}\XiphLoad.exe"; Tasks: desktopicon
Name: "{userstartup}\XiphLoad"; Filename: "{app}\XiphLoad.exe"; Parameters: "--tray"; Tasks: autostart

[InstallDelete]
Type: files; Name: "{userstartup}\XiphLoad.lnk"; Tasks: not autostart

[Run]
Filename: "{app}\XiphLoad.exe"; Description: "Launch XiphLoad"; Flags: nowait postinstall skipifsilent
Filename: "{app}\connect.html"; Description: "Show how to connect Chrome, Edge or Brave"; Flags: shellexec nowait postinstall skipifsilent
