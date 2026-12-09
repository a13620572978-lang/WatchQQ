@echo off
chcp 936 >nul
title WatchQQ 关闭
echo 停止 ngrok / 桥接 / 网关 ...
taskkill /f /im ngrok.exe >nul 2>&1
for /f "tokens=2" %%i in ('tasklist /fi "windowtitle eq watchqq-bridge*" /fo list ^| findstr /i "PID:"') do taskkill /f /pid %%i >nul 2>&1
for /f "tokens=2" %%i in ('tasklist /fi "windowtitle eq watchqq-gateway*" /fo list ^| findstr /i "PID:"') do taskkill /f /pid %%i >nul 2>&1
echo 已停止。QQ 保持登录，需要的话自己关。
pause