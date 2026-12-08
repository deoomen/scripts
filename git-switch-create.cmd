@echo off
rem Shim so `git-switch-create` resolves from cmd / PowerShell / Git Bash when this folder is on PATH.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0git-switch-create.ps1" %*
exit /b %ERRORLEVEL%
