# PHP and Composer Setup for Windows

This repository contains automated scripts to set up PHP and Composer on Windows for Drupal development.

## 🚀 Quick Start

### Option 1: Automated PowerShell Script (Recommended)
```powershell
# Run as Administrator
powershell -ExecutionPolicy Bypass -File setup-php-composer.ps1 -PhpZipPath "C:\path\to\php.zip"
```

### Option 2: Manual Setup Guide
```cmd
# Run as Administrator
setup-php-composer.bat
```

## 📋 Prerequisites

- **Windows 10/11**
- **Administrator privileges**
- **Internet connection** (for downloading Composer)
- **PHP zip file** (download from https://windows.php.net/download/)

## 📁 Files Overview

| File | Description |
|------|-------------|
| `setup-php-composer.ps1` | **Main automated script** - Handles everything automatically |
| `setup-php-composer.bat` | **Manual guide script** - Opens download pages and provides instructions |
| `install-php-composer.bat` | **Legacy helper script** - Basic installation guide |

## 🔧 What the Scripts Do

### Automated Script (`setup-php-composer.ps1`)

✅ **Automatic PHP Setup:**
- Finds your downloaded PHP zip file
- Extracts it to `C:\PHP`
- Creates `php.ini` from development template
- Enables all required PHP extensions

✅ **PHP Extensions Enabled:**
- `openssl` - For secure HTTPS transfers
- `curl` - For HTTP requests
- `mbstring` - For multibyte string handling
- `fileinfo` - For file type detection
- `zip` - For archive handling
- `gd` - For image processing
- `pdo_mysql` - For database connectivity
- `mysqli` - For MySQL database

✅ **Composer Installation:**
- Downloads Composer installer
- Installs Composer to PHP directory
- Creates `composer.bat` for easier access
- Tests Composer functionality

✅ **Environment Setup:**
- Adds PHP directory to system PATH
- Adds PHP to current session PATH
- Tests global command access

## 🛠️ Usage Instructions

### Method 1: Automated Setup (Recommended)

1. **Download PHP:**
   - Go to https://windows.php.net/download/
   - Download **Thread Safe** version of PHP 8.2+
   - Save to your Downloads folder

2. **Run the Script:**
   ```powershell
   # Right-click PowerShell and select "Run as Administrator"
   powershell -ExecutionPolicy Bypass -File setup-php-composer.ps1
   ```

3. **Or specify PHP zip location:**
   ```powershell
   powershell -ExecutionPolicy Bypass -File setup-php-composer.ps1 -PhpZipPath "C:\Users\YourName\Downloads\php-8.2.29.zip"
   ```

4. **Restart Terminal:**
   - Close the PowerShell window
   - Open a new PowerShell window
   - Test with: `php -v` and `composer --version`

### Method 2: Manual Setup

1. **Run the guide script:**
   ```cmd
   # Right-click Command Prompt and select "Run as Administrator"
   setup-php-composer.bat
   ```

2. **Follow the on-screen instructions:**
   - Download PHP and extract to `C:\PHP`
   - Download and run Composer installer
   - Test the installation

## 🧪 Testing the Installation

After setup, test your installation:

```powershell
# Test PHP
php -v

# Test Composer
composer --version

# Test Composer with batch file
C:\PHP\composer.bat --version
```

Expected output:
```
PHP 8.2.29 (cli) (built: Jul  1 2025 20:19:51) (NTS Visual C++ 2019 x64)
Composer version 2.8.11 2025-08-21 11:29:39
```

## 📦 Downloading Drupal

Once PHP and Composer are working:

```powershell
# Navigate to your project directory
cd C:\your-project-directory

# Download Drupal 10.5
composer create-project drupal/recommended-project:^10.5 code

# Or use the batch file if global composer doesn't work
C:\PHP\composer.bat create-project drupal/recommended-project:^10.5 code
```

## 🔧 Troubleshooting

### Issue: "php is not recognized"
**Solution:**
1. Restart your terminal/PowerShell
2. Or use full path: `C:\PHP\php.exe`

### Issue: "composer is not recognized"
**Solution:**
1. Restart your terminal/PowerShell
2. Or use batch file: `C:\PHP\composer.bat`
3. Or use full path: `C:\PHP\php.exe C:\PHP\composer`

### Issue: PowerShell execution policy error
**Solution:**
```powershell
# Use bypass flag
powershell -ExecutionPolicy Bypass -File setup-php-composer.ps1
```

### Issue: Composer installation fails
**Solution:**
1. Make sure PHP extensions are enabled
2. Check internet connection
3. Try running as Administrator

### Issue: PATH not updating
**Solution:**
1. Restart your computer
2. Or manually add `C:\PHP` to system PATH
3. Or use full paths to executables

## 📂 Directory Structure

After successful installation:
```
C:\PHP\
├── php.exe              # PHP executable
├── php.ini              # PHP configuration
├── composer             # Composer executable
├── composer.bat         # Composer batch file
├── ext\                 # PHP extensions
└── ...                  # Other PHP files
```

## 🎯 Next Steps

1. **Set up a web server** (Apache/Nginx) or use PHP's built-in server
2. **Configure database** (MySQL/PostgreSQL)
3. **Run Drupal installation** via web interface
4. **Start developing** your Drupal site!

## 📚 Additional Resources

- [Drupal Installation Guide](https://www.drupal.org/docs/installing-drupal)
- [PHP Documentation](https://www.php.net/docs.php)
- [Composer Documentation](https://getcomposer.org/doc/)
- [Drupal Development Guide](https://www.drupal.org/docs/user_guide/en/index.html)

## 🤝 Support

If you encounter issues:

1. **Check the troubleshooting section above**
2. **Verify you're running as Administrator**
3. **Ensure PHP zip file is valid**
4. **Check internet connection for Composer download**

## 📝 Script Parameters

The PowerShell script accepts these parameters:

```powershell
# Specify PHP zip location
.\setup-php-composer.ps1 -PhpZipPath "C:\path\to\php.zip"

# Specify custom installation directory
.\setup-php-composer.ps1 -InstallPath "C:\MyPHP"

# Combine parameters
.\setup-php-composer.ps1 -PhpZipPath "C:\path\to\php.zip" -InstallPath "C:\MyPHP"
```

## ✅ Success Indicators

You'll know the setup was successful when:

- ✅ `php -v` shows PHP version
- ✅ `composer --version` shows Composer version
- ✅ All PHP extensions are enabled
- ✅ Drupal downloads without errors
- ✅ No error messages during installation

---

**Happy Drupal development! 🎉**
