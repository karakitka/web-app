@echo off
cd /d "%~dp0"
dotnet restore MaterialLab.sln && dotnet build MaterialLab.sln --no-restore
pause
