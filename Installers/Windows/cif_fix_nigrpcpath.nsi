; CIF Fix NI gRPC Path Windows installer
; Installs gRPC library files to Program Files\NI\Libraries, preserving subdirectory structure.

!include "MUI2.nsh"

!define PRODUCT_NAME "CIF Fix NI gRPC Path"
!define PRODUCT_VERSION "0.1.1.0"
!define PACKAGE_NAME "cif-fixnigrpcpath"
!define PRODUCT_PUBLISHER "Dome Automation"
!define PRODUCT_UNINST_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\CIF_Fix_NI_gRPC_Path"
!define INSTALL_DIR "$PROGRAMFILES64\NI\Libraries"
!define UNINSTALLER_NAME "${PACKAGE_NAME}-Uninstall.exe"

Name "${PRODUCT_NAME} ${PRODUCT_VERSION}"
OutFile "${PACKAGE_NAME}-${PRODUCT_VERSION}.exe"
InstallDir "${INSTALL_DIR}"
RequestExecutionLevel admin
ShowInstDetails show
ShowUnInstDetails show

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_TEXT "Setup has successfully installed ${PRODUCT_NAME}.$\r$\n$\r$\nIf you are using the NI gRPC library from LabVIEW you should also install the CIF Fix NI gRPC Path package using VIPM."
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "English"

Section "Install"
  SetOutPath "${INSTALL_DIR}"
  File /r "resource\*.*"

  WriteUninstaller "${INSTALL_DIR}\${UNINSTALLER_NAME}"

  WriteRegStr HKLM "${PRODUCT_UNINST_KEY}" "DisplayName" "${PRODUCT_NAME}"
  WriteRegStr HKLM "${PRODUCT_UNINST_KEY}" "UninstallString" "$\"${INSTALL_DIR}\${UNINSTALLER_NAME}$\""
  WriteRegStr HKLM "${PRODUCT_UNINST_KEY}" "DisplayVersion" "${PRODUCT_VERSION}"
  WriteRegStr HKLM "${PRODUCT_UNINST_KEY}" "Publisher" "${PRODUCT_PUBLISHER}"
  WriteRegStr HKLM "${PRODUCT_UNINST_KEY}" "InstallLocation" "${INSTALL_DIR}"
  WriteRegDWORD HKLM "${PRODUCT_UNINST_KEY}" "NoModify" 1
  WriteRegDWORD HKLM "${PRODUCT_UNINST_KEY}" "NoRepair" 1
SectionEnd

Section "Uninstall"
  Delete "${INSTALL_DIR}\Win64\feature_config.ini"
  Delete "${INSTALL_DIR}\Win64\labview_grpc_server.dll"
  Delete "${INSTALL_DIR}\Win32\labview_grpc_server.dll"
  Delete "${INSTALL_DIR}\Linux\liblabview_grpc_server.so"
  Delete "${INSTALL_DIR}\LinuxRT\liblabview_grpc_server.so"
  RMDir "${INSTALL_DIR}\Win64"
  RMDir "${INSTALL_DIR}\Win32"
  RMDir "${INSTALL_DIR}\Linux"
  RMDir "${INSTALL_DIR}\LinuxRT"
  Delete "${INSTALL_DIR}\${UNINSTALLER_NAME}"
  DeleteRegKey HKLM "${PRODUCT_UNINST_KEY}"
SectionEnd
