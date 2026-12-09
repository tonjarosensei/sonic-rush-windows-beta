@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -STA -File "%~dp0Build-SonicRush.ps1" %*
set "result=%errorlevel%"
echo.
pause
exit /b %result%
