@echo off
if "%~1"=="" (
  echo Drag your gxrom-p/gxrom-r file or matching ZIP onto this batch file.
  pause
  exit /b 2
)
call "%~dp0MAKE_FIRMWARE.bat" pico-plus-2-w "%~1"
