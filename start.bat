@echo off
cd /d "%~dp0"
if not exist .env powershell -NoProfile -Command "[IO.File]::WriteAllText((Join-Path (Get-Location) \".env\"), (\"POSTGRES_PASSWORD=\" + [guid]::NewGuid().ToString(\"N\") + [guid]::NewGuid().ToString(\"N\") + \"`n\"))"
if not exist backups mkdir backups
docker compose up -d
if errorlevel 1 (
  echo.
  echo Docker Desktop is not running, or this is the first start without internet.
  pause
  exit /b 1
)
timeout /t 8 >nul
start http://localhost:3000
