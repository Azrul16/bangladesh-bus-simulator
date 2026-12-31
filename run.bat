@echo off
setlocal
if not exist "%~dp0builds\windows\BangladeshBusSimulator.exe" (
    echo Phase 0 has no playable build. Future Windows exports belong in builds\windows\BangladeshBusSimulator.exe.
    exit /b 0
)
"%~dp0builds\windows\BangladeshBusSimulator.exe" %*
exit /b %errorlevel%
