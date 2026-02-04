# Python安装脚本
Write-Host "Checking Python installation..." -ForegroundColor Green

try {
    python --version 2>$null
    Write-Host "Python is already installed!" -ForegroundColor Green
    Read-Host "Press Enter to exit"
    exit 0
} catch {
    Write-Host "Python not found, downloading..." -ForegroundColor Yellow
}

$tempDir = "$env:TEMP\python-install"
if (!(Test-Path $tempDir)) {
    New-Item -ItemType Directory -Path $tempDir | Out-Null
}

$pythonUrl = "https://www.python.org/ftp/python/3.12.7/python-3.12.7-amd64.exe"
$installerPath = "$tempDir\python-installer.exe"

Write-Host "Downloading Python installer..." -ForegroundColor Yellow

try {
    Invoke-WebRequest -Uri $pythonUrl -OutFile $installerPath -UseBasicParsing
    Write-Host "Download complete!" -ForegroundColor Green
    
    Write-Host "Installing Python (this may take a few minutes)..." -ForegroundColor Yellow
    Start-Process -FilePath $installerPath -ArgumentList "/quiet", "InstallAllUsers=1", "PrependPath=1" -Wait
    
    Write-Host "Installation complete!" -ForegroundColor Green
    Write-Host "You can now run: python -m http.server 8000" -ForegroundColor Cyan
    
} catch {
    Write-Host "Download failed. Please install manually from: https://www.python.org/downloads/" -ForegroundColor Red
} finally {
    if (Test-Path $installerPath) {
        Remove-Item $installerPath -Force
    }
}

Read-Host "Press Enter to exit"
