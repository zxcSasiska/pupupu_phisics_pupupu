@echo off
setlocal
chcp 65001 >nul
title RBMK Host Launcher

cd /d "%~dp0"

set "PORT=8000"
set "GAME_FILE=chernobyl-operator-rbmk.html"
set "CF_BIN=%~dp0cloudflared.exe"

if not exist "%GAME_FILE%" (
  echo [ERROR] Файл игры не найден: %GAME_FILE%
  echo Положи этот .bat в ту же папку, где лежит HTML игры.
  pause
  exit /b 1
)

where py >nul 2>nul
if errorlevel 1 (
  echo [ERROR] Не найден Python launcher (py).
  echo Установи Python с python.org и включи "Add Python to PATH".
  pause
  exit /b 1
)

if not exist "%CF_BIN%" (
  echo cloudflared.exe не найден, скачиваю...
  powershell -NoProfile -ExecutionPolicy Bypass -Command "try { Invoke-WebRequest -Uri 'https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-windows-amd64.exe' -OutFile '%CF_BIN%' -UseBasicParsing; exit 0 } catch { Write-Host $_.Exception.Message; exit 1 }"
  if errorlevel 1 (
    echo [ERROR] Не удалось скачать cloudflared.exe
    echo Проверь интернет и запусти start-rbmk-host.bat снова.
    pause
    exit /b 1
  )
)

echo.
echo === Запуск локального сервера ===
start "RBMK Local Server" cmd /k "cd /d ""%~dp0"" && py -3 -m http.server %PORT% --bind 0.0.0.0"

timeout /t 2 /nobreak >nul

echo === Запуск публичной ссылки Cloudflare ===
start "RBMK Cloudflare Tunnel" cmd /k "cd /d ""%~dp0"" && cloudflared.exe tunnel --url http://localhost:%PORT% --no-autoupdate"

echo.
echo Открываю игру локально для проверки...
start "" "http://localhost:%PORT%/%GAME_FILE%"

echo.
echo ------------------------------------------------------------
echo Готово.
echo 1) В окне "RBMK Cloudflare Tunnel" появится строка:
echo    https://.......trycloudflare.com
echo 2) Добавь к ссылке путь /%GAME_FILE%
echo    Пример: https://example.trycloudflare.com/%GAME_FILE%
echo 3) Эту ссылку можно открыть на другом ПК/телефоне.
echo ------------------------------------------------------------
echo.
echo Для остановки хостинга запусти файл: stop-rbmk-host.bat
echo.
pause
exit /b 0
