@echo off
echo PHP and Composer Setup Script (Batch Version)
echo =============================================
echo.

REM Check if running as administrator
net session >nul 2>&1
if %errorLevel% == 0 (
    echo Running as Administrator - Good!
) else (
    echo This script needs to be run as Administrator!
    echo Right-click Command Prompt and select "Run as Administrator"
    pause
    exit /b 1
)

echo.
echo This batch script will guide you through the setup process.
echo For automated setup, use the PowerShell script instead:
echo   powershell -ExecutionPolicy Bypass -File setup-php-composer.ps1
echo.

pause

echo Step 1: Please download PHP from:
echo https://windows.php.net/download/
echo.
echo Download the Thread Safe version and extract it to C:\PHP
echo.

pause

echo Step 2: Please download Composer from:
echo https://getcomposer.org/Composer-Setup.exe
echo.
echo Run the installer and make sure it detects your PHP installation.
echo.

pause

echo Step 3: Testing installation...
echo Please open a new Command Prompt and test:
echo   php -v
echo   composer --version
echo.

echo Step 4: If commands work, download Drupal:
echo   cd C:\your-project-directory
echo   composer create-project drupal/recommended-project:^10.5 code
echo.

echo Setup guide completed!
pause
