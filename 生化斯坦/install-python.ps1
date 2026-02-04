# Python自动安装脚本
Write-Host "正在检查Python是否已安装..." -ForegroundColor Green

# 检查Python是否已安装
try {
    $pythonVersion = python --version 2>$null
    Write-Host "发现已安装的Python: $pythonVersion" -ForegroundColor Green
    Write-Host "无需重新安装，可以直接使用！" -ForegroundColor Green
    Read-Host "按Enter键退出"
    exit 0
} catch {
    Write-Host "未找到Python，开始下载安装..." -ForegroundColor Yellow
}

# 创建临时目录
$tempDir = "$env:TEMP\python-install"
if (!(Test-Path $tempDir)) {
    New-Item -ItemType Directory -Path $tempDir | Out-Null
}

# Python下载URL（最新稳定版本）
$pythonUrl = "https://www.python.org/ftp/python/3.12.7/python-3.12.7-amd64.exe"
$installerPath = "$tempDir\python-installer.exe"

Write-Host "正在下载Python安装程序..." -ForegroundColor Yellow
Write-Host "下载地址: $pythonUrl"

# 下载Python安装程序
try {
    Invoke-WebRequest -Uri $pythonUrl -OutFile $installerPath -UseBasicParsing
    Write-Host "下载完成！" -ForegroundColor Green
} catch {
    Write-Host "下载失败，请检查网络连接" -ForegroundColor Red
    Write-Host "你也可以手动访问以下地址下载：" -ForegroundColor Yellow
    Write-Host "https://www.python.org/downloads/" -ForegroundColor Cyan
    Read-Host "按Enter键退出"
    exit 1
}

# 静默安装Python
Write-Host "正在安装Python（这可能需要几分钟）..." -ForegroundColor Yellow
try {
    $process = Start-Process -FilePath $installerPath -ArgumentList "/quiet", "InstallAllUsers=1", "PrependPath=1", "Include_test=0" -Wait -PassThru
    
    if ($process.ExitCode -eq 0) {
        Write-Host "Python安装成功！" -ForegroundColor Green
        Write-Host "正在刷新环境变量..." -ForegroundColor Yellow
        
        # 刷新环境变量
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
        
        # 验证安装
        Start-Sleep -Seconds 3
        try {
            $pythonVersion = python --version 2>$null
            Write-Host "安装验证成功！Python版本: $pythonVersion" -ForegroundColor Green
        } catch {
            Write-Host "安装完成，但需要重启命令行才能使用python命令" -ForegroundColor Yellow
        }
    } else {
        Write-Host "安装失败，错误代码: $($process.ExitCode)" -ForegroundColor Red
        Write-Host "请尝试手动安装" -ForegroundColor Yellow
    }
} catch {
    Write-Host "安装过程中出现错误" -ForegroundColor Red
    Write-Host "请尝试手动运行安装程序: $installerPath" -ForegroundColor Yellow
} finally {
    # 清理临时文件
    if (Test-Path $installerPath) {
        Remove-Item $installerPath -Force
    }
    if (Test-Path $tempDir) {
        Remove-Item $tempDir -Recurse -Force
    }
}

Write-Host "安装脚本执行完成！" -ForegroundColor Cyan
Write-Host "现在你可以运行: python -m http.server 8000" -ForegroundColor Green
Read-Host "按Enter键退出"
