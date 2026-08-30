@echo off
setlocal
if "%~2"=="" (
  echo Usage: MAKE_FIRMWARE.bat ^<pico-plus-2^|pico-plus-2-w^> gxrom-p-or-r-or-zip
  pause
  exit /b 2
)
if /I "%~1"=="pico-plus-2" set "BOARD_SLUG=pico_plus_2"
if /I "%~1"=="pico-plus-2-w" set "BOARD_SLUG=pico_plus_2_w"
if not defined BOARD_SLUG (
  echo Unknown board "%~1". Choose pico-plus-2 or pico-plus-2-w.
  pause
  exit /b 2
)
py -3 "%~dp0tools\make_uf2.py" "%~dp0hp48gx_picocalc_%BOARD_SLUG%_template.uf2" "%~2" "%~dp0hp48gx_picocalc_%BOARD_SLUG%.uf2"
if errorlevel 1 (
  echo Firmware creation failed.
  pause
  exit /b 1
)
echo.
echo Ready to flash: %~dp0hp48gx_picocalc_%BOARD_SLUG%.uf2
pause
