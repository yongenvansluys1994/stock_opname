@echo off
echo ========================================
echo   Restarting Laravel Development Server
echo ========================================
echo.
echo Stopping any existing Laravel server...
taskkill /F /IM php.exe 2>nul
timeout /t 2 /nobreak >nul
echo.
echo Starting Laravel server on port 8000...
cd /d "%~dp0"
start cmd /k "php artisan serve"
echo.
echo Server started! Check the new window.
echo Press any key to close this window...
pause >nul
