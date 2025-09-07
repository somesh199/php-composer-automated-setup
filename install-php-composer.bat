@echo off
echo PHP and Composer Installation Helper
echo =====================================
echo.

echo This script will help you install PHP and Composer on Windows.
echo Please run this as Administrator for best results.
echo.

pause

echo Step 1: Opening PHP download page...
start https://windows.php.net/download/

echo.
echo Please download the Thread Safe version of PHP 8.2+ 
echo and extract it to C:\PHP
echo.

pause

echo Step 2: Opening Composer download page...
start https://getcomposer.org/Composer-Setup.exe

echo.
echo Please download and run the Composer installer.
echo Make sure it detects your PHP installation.
echo.

pause

echo Step 3: Testing installation...
echo Please open a new Command Prompt and run:
echo   php -v
echo   composer -V
echo.

echo Step 4: Download Drupal...
echo Once PHP and Composer are working, run:
echo   cd C:\your-project-directory
echo   composer create-project drupal/recommended-project:^10.5 code
echo.

pause
