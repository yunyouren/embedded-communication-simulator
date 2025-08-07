@echo off
echo 正在启动嵌入式通信模拟器（生产模式）...
echo.

REM 检查构建文件是否存在
if not exist "dist" (
    echo 正在构建生产版本...
    npm run build
    if %errorlevel% neq 0 (
        echo 构建失败
        pause
        exit /b 1
    )
)

REM 启动预览服务器
echo 启动预览服务器...
echo 请在浏览器中访问: http://localhost:4173
echo 按 Ctrl+C 停止服务器
echo.
npm run preview

pause