; ALC Software · Windows kurulum dosyası (Inno Setup 6).
; Doğrudan derlenmez: kurulum_olustur.ps1 önce sürüm derlemesini alır, sonra bu betiği
; /DSurum=<pubspec sürümü> ile derler. Çıktı: kurulum\cikti\ALC-Software-Kurulum-<sürüm>.exe
;
; Kurulum kullanıcı başınadır (yönetici izni istemez): program %LOCALAPPDATA%\Programs\ALC Software
; altına kurulur. Veriler (%APPDATA%\ALC Software) kaldırmada silinmez; yedek ve ayarlar kalır.

#ifndef Surum
  #error "Surum verilmedi; kurulum_olustur.ps1 ile derleyin."
#endif

#define Ad "ALC Software"
#define Exe "alc_program.exe"
#define Derleme "..\app\build\windows\x64\runner\Release"
; ISCC 32 bitlik bir süreç: System32 ona SysWOW64 olarak görünür. 64 bitlik VC++ dosyalarına Sysnative üzerinden ulaşılır.
#if FileExists(GetEnv("SystemRoot") + "\Sysnative\vcruntime140_1.dll")
  #define Sistem GetEnv("SystemRoot") + "\Sysnative"
#else
  #define Sistem GetEnv("SystemRoot") + "\System32"
#endif

[Setup]
AppId={{1952CC85-AC8B-40E9-A47A-508693326456}
AppName={#Ad}
AppVersion={#Surum}
AppVerName={#Ad} {#Surum}
AppPublisher=ALC Software
AppPublisherURL=https://alcsoftware.com.tr
AppSupportURL=https://github.com/abdullatifcakmak/alc-program
DefaultDirName={localappdata}\Programs\{#Ad}
DefaultGroupName={#Ad}
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
OutputDir=cikti
OutputBaseFilename=ALC-Software-Kurulum-{#Surum}
SetupIconFile=..\app\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#Exe}
UninstallDisplayName={#Ad}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
; Program açıkken güncelleme kurulursa kapatılması istenir.
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "tr"; MessagesFile: "compiler:Languages\Turkish.isl"

[Tasks]
Name: "masaustu"; Description: "Masaüstüne kısayol koy"; GroupDescription: "Kısayollar:"

[Files]
; Flutter derlemesinin tamamı (exe, eklenti DLL'leri, data klasörü).
Source: "{#Derleme}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
; Visual C++ çalışma dosyaları: Flutter programı bunlarsız açılmaz; programın yanına konur, sisteme kurulmaz.
Source: "{#Sistem}\msvcp140.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Sistem}\vcruntime140.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Sistem}\vcruntime140_1.dll"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\{#Ad}"; Filename: "{app}\{#Exe}"
Name: "{autodesktop}\{#Ad}"; Filename: "{app}\{#Exe}"; Tasks: masaustu

[Run]
Filename: "{app}\{#Exe}"; Description: "{#Ad} programını aç"; Flags: nowait postinstall skipifsilent
