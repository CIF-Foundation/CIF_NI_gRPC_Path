@echo off
setlocal

set "NSIS=%ProgramFiles(x86)%\NSIS\makensis.exe"
if not exist "%NSIS%" (
  echo Error: NSIS not found at "%NSIS%"
  exit /b 1
)

pushd "%~dp0"
"%NSIS%" "cif_fix_nigrpcpath.nsi"
if errorlevel 1 (
  popd
  exit /b 1
)

echo Successfully created cif-fixnigrpcpath-0.1.2.0.exe
popd
endlocal
