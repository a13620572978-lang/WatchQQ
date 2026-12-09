@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo 正在启动 PC 端桥接（手表连这个）...
echo   监听 0.0.0.0:3003 → 网关 ws://127.0.0.1:3002
echo 关掉这个窗口 = 桥接停止。
echo.
"C:\Users\WIT_User\AppData\Local\kndbot\gateway\node.exe" "%~dp0bridge.mjs"
pause
