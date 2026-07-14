@echo off
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command ^
  "$env:PUB_CACHE=(Get-Item '.').PSDrive.Root+'FlutterPubCache'; [Environment]::SetEnvironmentVariable('PUB_CACHE',$env:PUB_CACHE,'User'); if(Test-Path android\gradlew.bat){Push-Location android; .\gradlew.bat --stop; Pop-Location}; Get-Process java,javaw,cmake,ninja -ErrorAction SilentlyContinue ^| Stop-Process -Force -ErrorAction SilentlyContinue; Remove-Item -Recurse -Force build,.dart_tool,.gradle,android\.gradle,android\app\build -ErrorAction SilentlyContinue; flutter clean; flutter pub get"
pause
