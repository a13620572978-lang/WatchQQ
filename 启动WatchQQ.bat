@echo off
chcp 936 >nul
title WatchQQ 手动启动
set "ROOT=%~dp0"
set "GW=C:\Users\WIT_User\AppData\Local\kndbot\gateway"
set "NODE=%GW%\node.exe"
set "TOOL=%ROOT%tools"
set "LOG=%TOOL%\startup.log"
set SNOWLUMA_HOOK_AUTOLOAD=1
echo ==== %date% %time% ==== > "%LOG%"

echo [1/4] 启动网关...
echo [1/4] gateway >> "%LOG%"
start "watchqq-gateway" /min cmd /c "cd /d %GW% && %NODE% index.mjs >> %GW%\gateway-console.log 2>&1"

echo [2/4] 启动 QQ...
echo [2/4] qq >> "%LOG%"
if exist "D:\qq\QQ.exe" (start "" "D:\qq\QQ.exe") else (echo QQ 路径不存在：D:\qq\QQ.exe >> "%LOG%")

echo [3/4] 等待 QQ 注入（端口 3002，最多 120 秒）...
set /a n=0
:wait
timeout /t 2 /nobreak >nul
netstat -ano | findstr ":3002" | findstr "LISTENING" >nul && goto up
set /a n+=1
if %n% geq 60 goto up
goto wait
:up
echo [3/4] port3002 up after %n% checks >> "%LOG%"

echo [4/5] 启动 WristFeed 中转 3011（抖音）...
echo [4/5] wristfeed-relay >> "%LOG%"
if exist "E:\文档\deepseek-harness\default-workspace\WristFeed\tools\relay-run.bat" (
  start "wristfeed-relay" /min cmd /c "E:\文档\deepseek-harness\default-workspace\WristFeed\tools\relay-run.bat >> E:\文档\deepseek-harness\default-workspace\WristFeed\tools\relay.log 2>&1"
) else (
  echo 缺少 WristFeed\tools\relay-run.bat >> "%LOG%"
)

echo [5/5] 启动桥接...
echo [5/5] bridge >> "%LOG%"
start "watchqq-bridge" /min cmd /c "%NODE% %TOOL%\bridge.mjs >> %TOOL%\bridge.log 2>&1"

if exist "%TOOL%\ngrok.exe" (
  echo ngrok... >> "%LOG%"
  start "watchqq-ngrok" /min cmd /c "%TOOL%\ngrok.exe http 3003 --config "%TOOL%\ngrok.yml" --log=stdout > "%TOOL%\ngrok.log" 2>&1"
  timeout /t 6 /nobreak >nul
  if exist "%TOOL%\publish-endpoint.ps1" powershell -NoProfile -ExecutionPolicy Bypass -File "%TOOL%\publish-endpoint.ps1" >> "%LOG%" 2>&1
)

echo.
echo 完成：网关 3001/3002、桥接 3003、WristFeed 中转 3011 已启动。
echo 手表上的 WatchQQ 直接打开即可。
echo 本次日志：%LOG%
echo.
pause