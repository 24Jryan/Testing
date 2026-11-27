@echo off
set "WORK_DIR=%TEMP%\prov_setup"
set "TARGET_DIR=C:\Program Files\Test"

:: 1. Create clean temp and target directories
if not exist "%WORK_DIR%" mkdir "%WORK_DIR%"
if not exist "%TARGET_DIR%" mkdir "%TARGET_DIR%"

:: 2. Download the zip file

if %ERRORLEVEL% neq 0 (
    echo Download failed.
    exit /b 1
)

:: 3. Extract the zip inside the temp folder
tar.exe -xf "%WORK_DIR%\package.zip" -C "%WORK_DIR%"

:: 4. Move the exe (or entire extracted contents) to the final directory
move /Y "%WORK_DIR%\installer.exe" "%TARGET_DIR%\installer.exe"

:: 5. Run the exe if it's an installer (remove this line if it's a standalone portable app)
"%TARGET_DIR%\installer.exe" /S

:: 6. Clean up the temp folder
rmdir /S /Q "%WORK_DIR%"
