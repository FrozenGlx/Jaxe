@echo off
setlocal
title Install Jaxe Steam Controller Support

set "BUILD_ROOT=%~dp0.."
if not exist "%BUILD_ROOT%\jaxe.exe" set "BUILD_ROOT=%~dp0..\..\target\release"
set "PATCH_ROOT=%BUILD_ROOT%\steam-controller-support"

if not exist "%BUILD_ROOT%\jaxe.exe" (
  echo Could not find the Steam Input-enabled jaxe.exe.
  echo Build the Jaxe source first: cargo build --release -p jaxe
  pause
  exit /b 1
)
if not exist "%BUILD_ROOT%\steam_api64.dll" (
  echo Could not find steam_api64.dll beside the built jaxe.exe.
  echo Rebuild with the default steam-input feature enabled.
  pause
  exit /b 1
)
if not exist "%PATCH_ROOT%\steam-controller-support.vdf" (
  echo Could not find steam-controller-support\steam-controller-support.vdf beside this patch.
  pause
  exit /b 1
)
if not exist "%PATCH_ROOT%\patch-launcher.ps1" (
  echo Could not find steaminput\patch-launcher.ps1 beside this patch.
  pause
  exit /b 1
)

set "INSTALL_ROOT=%~1"
if not defined INSTALL_ROOT set /p "INSTALL_ROOT=Jaxe folder (the one with jaxe.ps1): "
if not defined INSTALL_ROOT exit /b 1
if not exist "%INSTALL_ROOT%\jaxe.ps1" (
  echo That folder does not contain jaxe.ps1.
  pause
  exit /b 1
)
set "BIN=%INSTALL_ROOT%\bin"
if not exist "%BIN%\jaxe.exe" (
  echo That folder does not contain bin\jaxe.exe.
  pause
  exit /b 1
)

if not exist "%BIN%\jaxe.exe.before-steam-controller-support" (
  copy /b "%BIN%\jaxe.exe" "%BIN%\jaxe.exe.before-steam-controller-support" >nul
  if errorlevel 1 (
    echo Could not back up the existing jaxe.exe.
    pause
    exit /b 1
  )
)
copy /b /y "%BUILD_ROOT%\jaxe.exe" "%BIN%\jaxe.exe" >nul || exit /b 1
copy /b /y "%BUILD_ROOT%\steam_api64.dll" "%BIN%\steam_api64.dll" >nul || exit /b 1
if not exist "%INSTALL_ROOT%\steam-controller-support" mkdir "%INSTALL_ROOT%\steam-controller-support"
copy /y "%PATCH_ROOT%\steam-controller-support.vdf" "%INSTALL_ROOT%\steam-controller-support\steam-controller-support.vdf" >nul || exit /b 1

set "STEAM_CONTROLLER_SUPPORT_LAUNCHER=%INSTALL_ROOT%\jaxe.ps1"
set "STEAM_CONTROLLER_SUPPORT_INI=%INSTALL_ROOT%\jaxe.ini"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%PATCH_ROOT%\patch-launcher.ps1"
if errorlevel 1 (
  echo The launcher patch did not apply. The previous jaxe.exe backup is available beside it.
  pause
  exit /b 1
)

echo.
echo Steam Controller Support patch installed. Choose it in System - Game window and input.
echo A backup of the previous executable is at bin\jaxe.exe.before-steam-controller-support.
pause
exit /b 0
