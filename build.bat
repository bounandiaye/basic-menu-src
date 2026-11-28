@echo off
rem Double-click build. Needs Git for Windows (Git Bash) - see README.
set "BASH=C:\Program Files\Git\bin\bash.exe"
if not exist "%BASH%" set "BASH=bash"
"%BASH%" "%~dp0build.sh"
pause
