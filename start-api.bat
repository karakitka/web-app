@echo off
cd /d "%~dp0"
dotnet run --project MaterialLab.API --launch-profile API
pause
