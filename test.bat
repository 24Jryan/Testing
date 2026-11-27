@echo off
set "WORK_DIR=%TEMP%\prov_setup"
set "TARGET_DIR=C:\Program Files\Test"
set "WIN_EXE_URL=https://api.github.com/repos/24Jryan/distro/actions/artifacts/12522325455/zip"

:: 1. Create clean temp and target directories
if not exist "%WORK_DIR%" mkdir "%WORK_DIR%"
if not exist "%TARGET_DIR%" mkdir "%TARGET_DIR%"

:: 2. Download the zip file directly into WORK_DIR
curl.exe -fsSL ^
  -H "Authorization: Bearer %GITHUB_TOKEN%" ^
  -H "Accept: application/octet-stream" ^
  "%WIN_EXE_URL%" ^
  -o "%WORK_DIR%\package.zip"

if %ERRORLEVEL% neq 0 (
    echo Download failed.
    rmdir /S /Q "%WORK_DIR%"
    exit /b 1
)

:: 3. Extract, move, run, and clean up
tar.exe -xf "%WORK_DIR%\package.zip" -C "%WORK_DIR%"
move /Y "%WORK_DIR%\installer.exe" "%TARGET_DIR%\installer.exe"
"%TARGET_DIR%\installer.exe" /S
rmdir /S /Q "%WORK_DIR%"
