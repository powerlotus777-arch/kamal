; OBS Studio 33.0.3 - Custom JavaScript for Browser Source (patch installer)
; Backs up the official obs-browser.dll and en-US.ini, puts in the patched
; ones, and adds an uninstaller that restores the originals.
Unicode true
!include "MUI2.nsh"
!include "LogicLib.nsh"
!include "x64.nsh"

!ifndef SRC
  !define SRC "..\obs-browser-customjs"
!endif

Name "OBS 33.0.3 Custom JavaScript"
OutFile "..\OBS-33.0.3-CustomJS-Setup.exe"
RequestExecutionLevel admin
InstallDir "$PROGRAMFILES64\obs-studio"
InstallDirRegKey HKLM "Software\OBS Studio" ""
BrandingText "Custom JavaScript for OBS Browser Source"

!define BROWSER "core\obs-browser"
!define BACKUP "core\obs-browser\customjs-backup"
!define UNINST_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\OBS-CustomJS"

!define MUI_DIRECTORYPAGE_TEXT_TOP "OBS Studio 33.0.3 ka folder chuniye (jisme bin aur core folder hain)."
!define MUI_PAGE_CUSTOMFUNCTION_LEAVE CheckDir
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_RUN "$INSTDIR\bin\64bit\obs64.exe"
!define MUI_FINISHPAGE_RUN_TEXT "OBS Studio kholein"
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

Function .onInit
  ${If} ${RunningX64}
    SetRegView 64
  ${EndIf}
  ReadRegStr $0 HKLM "Software\OBS Studio" ""
  ${If} $0 != ""
    StrCpy $INSTDIR $0
  ${EndIf}
FunctionEnd

Function CheckDir
  ${IfNot} ${FileExists} "$INSTDIR\${BROWSER}\obs-browser.dll"
    MessageBox MB_OK|MB_ICONEXCLAMATION "Is folder mein OBS 33 nahi mila:$\n$INSTDIR\${BROWSER}\obs-browser.dll$\n$\nSahi OBS folder chuniye."
    Abort
  ${EndIf}
FunctionEnd

Function CloseOBS
  retry:
  nsExec::ExecToStack 'cmd /c tasklist /FI "IMAGENAME eq obs64.exe" | find /I "obs64.exe"'
  Pop $1
  ${If} $1 == 0
    MessageBox MB_RETRYCANCEL|MB_ICONEXCLAMATION "OBS abhi khula hai. Use band karke Retry dabaiye." IDRETRY retry
    Abort
  ${EndIf}
FunctionEnd

Section "Install"
  Call CloseOBS
  ; Back up the originals once, so re-running never overwrites the real backup
  CreateDirectory "$INSTDIR\${BACKUP}"
  ${IfNot} ${FileExists} "$INSTDIR\${BACKUP}\obs-browser.dll"
    CopyFiles /SILENT "$INSTDIR\${BROWSER}\obs-browser.dll" "$INSTDIR\${BACKUP}\obs-browser.dll"
    CopyFiles /SILENT "$INSTDIR\${BROWSER}\data\locale\en-US.ini" "$INSTDIR\${BACKUP}\en-US.ini"
  ${EndIf}

  SetOverwrite on
  SetOutPath "$INSTDIR\${BROWSER}"
  File "${SRC}\core\obs-browser\obs-browser.dll"
  SetOutPath "$INSTDIR\${BROWSER}\data\locale"
  File "${SRC}\core\obs-browser\data\locale\en-US.ini"

  WriteUninstaller "$INSTDIR\${BACKUP}\Uninstall-CustomJS.exe"
  WriteRegStr HKLM "${UNINST_KEY}" "DisplayName" "OBS 33.0.3 Custom JavaScript patch"
  WriteRegStr HKLM "${UNINST_KEY}" "UninstallString" '"$INSTDIR\${BACKUP}\Uninstall-CustomJS.exe"'
  WriteRegStr HKLM "${UNINST_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegDWORD HKLM "${UNINST_KEY}" "NoModify" 1
  WriteRegDWORD HKLM "${UNINST_KEY}" "NoRepair" 1
SectionEnd

Function un.onInit
  ${If} ${RunningX64}
    SetRegView 64
  ${EndIf}
  ReadRegStr $0 HKLM "${UNINST_KEY}" "InstallLocation"
  ${If} $0 != ""
    StrCpy $INSTDIR $0
  ${EndIf}
FunctionEnd

Section "Uninstall"
  ${If} ${FileExists} "$INSTDIR\${BACKUP}\obs-browser.dll"
    CopyFiles /SILENT "$INSTDIR\${BACKUP}\obs-browser.dll" "$INSTDIR\${BROWSER}\obs-browser.dll"
    CopyFiles /SILENT "$INSTDIR\${BACKUP}\en-US.ini" "$INSTDIR\${BROWSER}\data\locale\en-US.ini"
  ${EndIf}
  Delete "$INSTDIR\${BACKUP}\obs-browser.dll"
  Delete "$INSTDIR\${BACKUP}\en-US.ini"
  DeleteRegKey HKLM "${UNINST_KEY}"
  Delete "$INSTDIR\${BACKUP}\Uninstall-CustomJS.exe"
  RMDir "$INSTDIR\${BACKUP}"
SectionEnd
