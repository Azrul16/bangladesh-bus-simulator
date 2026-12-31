@echo off
setlocal
set "PYTHONNOUSERSITE=1"
set "PYTHONPATH=%~dp0tools\python-packages"
"%~dp0tools\python\cpython-3.12.16-windows-x86_64-none\python.exe" %*
exit /b %errorlevel%
