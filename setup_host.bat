@echo off
:: ============================================================
::  SETUP - Run once on the HOST machine to create the share
::  Run as Administrator for best results
:: ============================================================
setlocal EnableDelayedExpansion

title LAN Chat Setup
color 0E
cls

echo.
echo  ╔══════════════════════════════════════════════╗
echo  ║   LAN CHAT  --  HOST SETUP  (Run as Admin)  ║
echo  ╚══════════════════════════════════════════════╝
echo.
echo  This script will:
echo    1. Create C:\LanChat  (the shared message folder)
echo    2. Share it on your network as "LanChat"
echo    3. Set read/write permissions for everyone on LAN
echo.
echo  Only ONE person needs to run this (the host).
echo  Others connect via \\HOST_IP\LanChat
echo.
pause

:: Create the directory
set "LOCAL_DIR=C:\LanChat"
if not exist "%LOCAL_DIR%" (
    mkdir "%LOCAL_DIR%"
    mkdir "%LOCAL_DIR%\msgs"
    mkdir "%LOCAL_DIR%\presence"
    echo  [+] Created %LOCAL_DIR%
) else (
    echo  [*] Folder already exists: %LOCAL_DIR%
    if not exist "%LOCAL_DIR%\msgs"     mkdir "%LOCAL_DIR%\msgs"
    if not exist "%LOCAL_DIR%\presence" mkdir "%LOCAL_DIR%\presence"
)

:: Remove existing share if any
net share LanChat /delete >nul 2>&1

:: Create the share
net share LanChat="%LOCAL_DIR%" /grant:Everyone,FULL >nul 2>&1
if errorlevel 1 (
    echo  [!] Could not create share. Are you running as Administrator?
    echo      Right-click setup.bat ^> "Run as administrator"
    pause
    exit /b
)

echo  [+] Network share created: \\%COMPUTERNAME%\LanChat

:: Get local IP
echo.
echo  ── Your network addresses ──────────────────────
for /f "tokens=2 delims=:" %%A in ('ipconfig ^| findstr /i "IPv4"') do (
    set "IP=%%A"
    set "IP=!IP: =!"
    echo    \\!IP!\LanChat
)
echo  ────────────────────────────────────────────────
echo.
echo  Share one of those paths with your teammates.
echo  They should edit the CHAT_DIR line in chat.bat to match.
echo.
echo  Example (edit in chat.bat line 10):
echo    set "CHAT_DIR=\\192.168.1.X\LanChat"
echo.

:: Also set Windows Firewall to allow file sharing
netsh advfirewall firewall set rule group="File and Printer Sharing" new enable=Yes >nul 2>&1
echo  [+] Windows Firewall: File and Printer Sharing enabled.
echo.
echo  Setup complete! Run chat.bat to start chatting.
echo.
pause
