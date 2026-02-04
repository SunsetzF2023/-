@echo off
echo 正在启动HTTP服务器...
echo 服务器地址: http://localhost:8000
echo 按 Ctrl+C 停止服务器
echo.

REM 尝试不同的Python命令
python -m http.server 8000 2>nul
if errorlevel 1 (
    python3 -m http.server 8000 2>nul
    if errorlevel 1 (
        py -m http.server 8000 2>nul
        if errorlevel 1 (
            echo 未找到Python，请确保Python已安装并添加到PATH
            echo 你可以从 https://www.python.org/downloads/ 下载安装
            pause
        )
    )
)
