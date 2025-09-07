# PowerShell script to automatically setup PHP and Composer on Windows
# This script will: extract PHP, configure it, install Composer, and set up environment variables

param(
    [string]$PhpZipPath = "",
    [string]$InstallPath = "C:\PHP"
)

Write-Host "PHP and Composer Setup Script" -ForegroundColor Green
Write-Host "=============================" -ForegroundColor Green

# Check if running as administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "This script needs to be run as Administrator!" -ForegroundColor Red
    Write-Host "Right-click PowerShell and select 'Run as Administrator'" -ForegroundColor Yellow
    exit 1
}

# Function to find PHP zip file
function Find-PhpZip {
    $possiblePaths = @(
        "$env:USERPROFILE\Downloads\php*.zip",
        "$env:USERPROFILE\Desktop\php*.zip",
        "C:\Users\*\Downloads\php*.zip",
        "C:\Users\*\Desktop\php*.zip"
    )
    
    foreach ($path in $possiblePaths) {
        $files = Get-ChildItem -Path $path -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending
        if ($files) {
            return $files[0].FullName
        }
    }
    return $null
}

# Step 1: Find or download PHP
if ($PhpZipPath -and (Test-Path $PhpZipPath)) {
    $phpZip = $PhpZipPath
    Write-Host "Using provided PHP zip: $phpZip" -ForegroundColor Green
} else {
    Write-Host "`nStep 1: Looking for PHP zip file..." -ForegroundColor Yellow
    $phpZip = Find-PhpZip
    
    if (-not $phpZip) {
        Write-Host "PHP zip file not found in common locations." -ForegroundColor Red
        Write-Host "Please download PHP from: https://windows.php.net/download/" -ForegroundColor Cyan
        Write-Host "Then run this script with: .\setup-php-composer.ps1 -PhpZipPath 'C:\path\to\php.zip'" -ForegroundColor Yellow
        exit 1
    }
    
    Write-Host "Found PHP zip: $phpZip" -ForegroundColor Green
}

# Step 2: Extract PHP
Write-Host "`nStep 2: Extracting PHP to $InstallPath..." -ForegroundColor Yellow
if (Test-Path $InstallPath) {
    Write-Host "Removing existing PHP installation..." -ForegroundColor Yellow
    Remove-Item $InstallPath -Recurse -Force
}

try {
    Expand-Archive -Path $phpZip -DestinationPath $InstallPath -Force
    Write-Host "PHP extracted successfully!" -ForegroundColor Green
} catch {
    Write-Host "Failed to extract PHP: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Step 3: Configure PHP
Write-Host "`nStep 3: Configuring PHP..." -ForegroundColor Yellow

# Create php.ini from development template
$phpIniDev = "$InstallPath\php.ini-development"
$phpIni = "$InstallPath\php.ini"

if (Test-Path $phpIniDev) {
    Copy-Item $phpIniDev $phpIni -Force
    Write-Host "Created php.ini from development template" -ForegroundColor Green
} else {
    Write-Host "Warning: php.ini-development not found!" -ForegroundColor Yellow
}

# Enable required extensions for Composer and Drupal
$extensions = @(
    "extension=openssl",
    "extension=curl", 
    "extension=mbstring",
    "extension=fileinfo",
    "extension=zip",
    "extension=gd",
    "extension=pdo_mysql",
    "extension=mysqli"
)

Write-Host "Enabling PHP extensions..." -ForegroundColor Yellow
$phpIniContent = Get-Content $phpIni

foreach ($extension in $extensions) {
    $extensionName = $extension -replace "extension=", ""
    $commentedExtension = ";$extension"
    
    if ($phpIniContent -contains $commentedExtension) {
        $phpIniContent = $phpIniContent -replace [regex]::Escape($commentedExtension), $extension
        Write-Host "  Enabled: $extensionName" -ForegroundColor Green
    } elseif ($phpIniContent -notcontains $extension) {
        # Add extension if not present
        $phpIniContent += $extension
        Write-Host "  Added: $extensionName" -ForegroundColor Green
    }
}

Set-Content -Path $phpIni -Value $phpIniContent
Write-Host "PHP configuration completed!" -ForegroundColor Green

# Step 4: Add PHP to PATH
Write-Host "`nStep 4: Adding PHP to system PATH..." -ForegroundColor Yellow
$currentPath = [Environment]::GetEnvironmentVariable("PATH", "Machine")
if ($currentPath -notlike "*$InstallPath*") {
    [Environment]::SetEnvironmentVariable("PATH", "$currentPath;$InstallPath", "Machine")
    Write-Host "PHP added to system PATH!" -ForegroundColor Green
} else {
    Write-Host "PHP already in system PATH!" -ForegroundColor Green
}

# Also add to current session PATH
$env:PATH += ";$InstallPath"
Write-Host "PHP added to current session PATH!" -ForegroundColor Green

# Step 5: Test PHP
Write-Host "`nStep 5: Testing PHP installation..." -ForegroundColor Yellow
try {
    $phpVersion = & "$InstallPath\php.exe" -v 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "PHP is working correctly!" -ForegroundColor Green
        Write-Host $phpVersion[0] -ForegroundColor Cyan
    } else {
        throw "PHP test failed"
    }
} catch {
    Write-Host "PHP test failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Step 6: Download Composer installer
Write-Host "`nStep 6: Downloading Composer installer..." -ForegroundColor Yellow
$composerInstaller = "$env:TEMP\composer-setup.php"
try {
    Invoke-WebRequest -Uri "https://getcomposer.org/installer" -OutFile $composerInstaller -UseBasicParsing
    Write-Host "Composer installer downloaded!" -ForegroundColor Green
} catch {
    Write-Host "Failed to download Composer installer: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Step 7: Install Composer
Write-Host "`nStep 7: Installing Composer..." -ForegroundColor Yellow
try {
    $composerInstall = & "$InstallPath\php.exe" $composerInstaller --install-dir="$InstallPath" --filename="composer" 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Composer installed successfully!" -ForegroundColor Green
    } else {
        throw "Composer installation failed: $composerInstall"
    }
} catch {
    Write-Host "Composer installation failed: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Make sure all PHP extensions are properly enabled." -ForegroundColor Yellow
    exit 1
}

# Step 8: Create Composer batch file for easier access
Write-Host "`nStep 8: Creating Composer batch file..." -ForegroundColor Yellow
$composerBat = "$InstallPath\composer.bat"
$composerBatContent = @"
@echo off
"$InstallPath\php.exe" "$InstallPath\composer" %*
"@
Set-Content -Path $composerBat -Value $composerBatContent
Write-Host "Composer batch file created!" -ForegroundColor Green

# Step 9: Test Composer
Write-Host "`nStep 9: Testing Composer..." -ForegroundColor Yellow
try {
    $composerVersion = & "$InstallPath\php.exe" "$InstallPath\composer" --version 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Composer is working correctly!" -ForegroundColor Green
        Write-Host $composerVersion[0] -ForegroundColor Cyan
    } else {
        throw "Composer test failed"
    }
} catch {
    Write-Host "Composer test failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Step 10: Test global commands
Write-Host "`nStep 10: Testing global command access..." -ForegroundColor Yellow
try {
    $phpTest = & "php" -v 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Global 'php' command working!" -ForegroundColor Green
    } else {
        Write-Host "Global 'php' command not working - will need to restart terminal" -ForegroundColor Yellow
    }
} catch {
    Write-Host "Global 'php' command not working - will need to restart terminal" -ForegroundColor Yellow
}

try {
    $composerTest = & "composer" --version 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Global 'composer' command working!" -ForegroundColor Green
    } else {
        Write-Host "Global 'composer' command not working - will need to restart terminal" -ForegroundColor Yellow
    }
} catch {
    Write-Host "Global 'composer' command not working - will need to restart terminal" -ForegroundColor Yellow
}

# Step 11: Cleanup
Write-Host "`nStep 11: Cleaning up temporary files..." -ForegroundColor Yellow
Remove-Item $composerInstaller -Force -ErrorAction SilentlyContinue
Write-Host "Cleanup completed!" -ForegroundColor Green

# Final summary
Write-Host "`n" + "="*60 -ForegroundColor Green
Write-Host "INSTALLATION COMPLETED SUCCESSFULLY!" -ForegroundColor Green
Write-Host "="*60 -ForegroundColor Green
Write-Host ""
Write-Host "PHP Location: $InstallPath" -ForegroundColor Cyan
Write-Host "Composer Location: $InstallPath\composer" -ForegroundColor Cyan
Write-Host "Composer Batch: $InstallPath\composer.bat" -ForegroundColor Cyan
Write-Host ""
Write-Host "IMPORTANT: To use PHP and Composer globally:" -ForegroundColor Yellow
Write-Host "1. CLOSE this PowerShell window completely" -ForegroundColor White
Write-Host "2. OPEN a new PowerShell window (as Administrator)" -ForegroundColor White
Write-Host "3. Test with: php -v" -ForegroundColor White
Write-Host "4. Test with: composer --version" -ForegroundColor White
Write-Host ""
Write-Host "Alternative (if global commands don't work):" -ForegroundColor Yellow
Write-Host "Use full paths: C:\PHP\php.exe and C:\PHP\composer.bat" -ForegroundColor White
Write-Host ""
Write-Host "To download Drupal:" -ForegroundColor Yellow
Write-Host "cd C:\your-project-directory" -ForegroundColor White
Write-Host "composer create-project drupal/recommended-project:^10.5 code" -ForegroundColor White
Write-Host ""
Write-Host "All PHP extensions for Drupal are enabled!" -ForegroundColor Green
