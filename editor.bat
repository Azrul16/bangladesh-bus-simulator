@echo off
setlocal
if not exist "%~dp0tools\godot\Godot_v4.8-stable_win64.exe" (
    echo Godot is missing. Run setup.bat.
    exit /b 1
)
start "" "%~dp0tools\godot\Godot_v4.8-stable_win64.exe" --editor --path "%~dp0game" %*
