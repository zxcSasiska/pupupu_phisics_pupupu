@echo off
setlocal
chcp 65001 >nul
title RBMK Host Stopper

echo Останавливаю окна хостинга...
taskkill /F /FI "IMAGENAME eq cmd.exe" /FI "WINDOWTITLE eq RBMK Local Server*" >nul 2>nul
taskkill /F /FI "IMAGENAME eq cmd.exe" /FI "WINDOWTITLE eq RBMK Cloudflare Tunnel*" >nul 2>nul

echo.
echo Готово. Если что-то осталось висеть на порту 8000:
echo   netstat -ano ^| findstr :8000
echo   taskkill /PID НОМЕР /F
echo.
pause
exit /b 0
