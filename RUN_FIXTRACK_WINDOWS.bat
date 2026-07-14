@echo off
cd /d "%~dp0"
echo Menjalankan perbaikan cache dan FixTrack...
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0repair_and_run_windows.ps1"
if errorlevel 1 (
  echo.
  echo Proses gagal. Salin seluruh pesan error terakhir untuk diperiksa.
  pause
)
