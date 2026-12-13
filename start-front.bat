@echo off
cd /d "%~dp0"
dotnet run --project MaterialLab.Front --launch-profile Front
pause
