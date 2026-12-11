@echo off
cd /d "%~dp0"
set CSC=%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe
if not exist "%CSC%" set CSC=%WINDIR%\Microsoft.NET\Framework\v4.0.30319\csc.exe
if not exist "%CSC%" (
  echo Could not find the .NET compiler on this PC.
  pause
  exit /b 1
)
"%CSC%" /nologo /target:exe /out:AutoWalk.exe AutoWalk.cs
if errorlevel 1 (
  echo Build failed.
  pause
  exit /b 1
)
echo.
echo Done! AutoWalk.exe was created in this folder. Run it, click your game, press F6.
pause
