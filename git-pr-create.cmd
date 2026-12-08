@echo off
rem Shim so `git-pr-create` resolves from cmd / PowerShell / Git Bash when this folder is on PATH.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0git-pr-create.ps1" %*
exit /b %ERRORLEVEL%
