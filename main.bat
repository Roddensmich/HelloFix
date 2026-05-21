@echo off
title Windows Hello repair
setlocal EnableExtensions

echo Windows Hello repair
echo github.com/Roddensmich
echo.

net session >nul 2>&1
if not %errorlevel%==0 (
    echo Run this as administrator.
    pause
    exit /b 1
)

echo Stopping services...
net stop NgcCtnrSvc >nul 2>&1
net stop NgcSvc >nul 2>&1

echo Closing related processes...
taskkill /f /im Microsoft.AAD.BrokerPlugin.exe >nul 2>&1
taskkill /f /im RuntimeBroker.exe >nul 2>&1

echo Clearing Hello container...
certutil -deleteHelloContainer >nul 2>&1

echo Removing old PIN data...
if exist "C:\Windows\ServiceProfiles\LocalService\AppData\Local\Microsoft\Ngc" (
    takeown /f "C:\Windows\ServiceProfiles\LocalService\AppData\Local\Microsoft\Ngc" /r /d y >nul 2>&1
    icacls "C:\Windows\ServiceProfiles\LocalService\AppData\Local\Microsoft\Ngc" /grant administrators:F /t >nul 2>&1
    rd /s /q "C:\Windows\ServiceProfiles\LocalService\AppData\Local\Microsoft\Ngc" >nul 2>&1
)

echo Clearing broker cache...
if exist "%LOCALAPPDATA%\Packages\Microsoft.AAD.BrokerPlugin_cw5n1h2txyewy\AC\TokenBroker" (
    rd /s /q "%LOCALAPPDATA%\Packages\Microsoft.AAD.BrokerPlugin_cw5n1h2txyewy\AC\TokenBroker" >nul 2>&1
)

echo Re-registering Microsoft account broker...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-AppxPackage Microsoft.AAD.BrokerPlugin | ForEach-Object { Add-AppxPackage -DisableDevelopmentMode -Register ($_.InstallLocation + '\AppxManifest.xml') }" >nul 2>&1

echo Starting services...
net start NgcSvc >nul 2>&1
net start NgcCtnrSvc >nul 2>&1

echo Done.
echo Restarting in 15 seconds...
timeout /t 15 /nobreak >nul
shutdown /r /t 0
