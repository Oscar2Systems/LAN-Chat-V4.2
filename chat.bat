@echo off
:: ============================================================
::  LAN CHAT - Decentralized Local WiFi Chat (Batch Edition)
::  Works over shared folder on local network. No server needed.
:: ============================================================
setlocal EnableDelayedExpansion

:: ── CONFIG ──────────────────────────────────────────────────
:: Set this to the shared folder path visible to ALL peers.
:: Each user must map/access the same folder.
:: Example: \\192.168.1.100\LanChat  OR  a mapped drive like Z:\LanChat
set "CHAT_DIR=\\%COMPUTERNAME%\LanChat"

:: Override: if you want to use a local folder for testing
:: set "CHAT_DIR=C:\LanChat"
:: ────────────────────────────────────────────────────────────

title LAN Chat - Loading...
color 0A
cls

echo.
echo  Oscar2 Systems BRAVO 4.3 
echo  --------------------------------------------------------
echo  Decentralized Local WiFi Chat  ^|  No server needed
echo  --------------------------------------------------------
echo.

:: Ask for username
set /p "USERNAME= Enter your name: "
if "%USERNAME%"=="" set "USERNAME=Anonymous"

:: Sanitize username (remove spaces, special chars that break filenames)
set "USERNAME=%USERNAME: =_%"
set "USERNAME=%USERNAME:/=_%"
set "USERNAME=%USERNAME:\=_%"

:: Check/create chat dir
if not exist "%CHAT_DIR%" (
    echo.
    echo  [!] Chat folder not found: %CHAT_DIR%
    echo.
    echo  Options:
    echo    1. Create a local folder for solo/testing
    echo    2. Enter a custom network path
    echo    3. Exit
    echo.
    set /p "CHOICE= Choose [1/2/3]: "
    if "!CHOICE!"=="1" (
        set "CHAT_DIR=%USERPROFILE%\Desktop\LanChat"
        mkdir "!CHAT_DIR!" 2>nul
        echo  [+] Created local folder: !CHAT_DIR!
    ) else if "!CHOICE!"=="2" (
        set /p "CHAT_DIR= Enter network path (e.g. \\192.168.1.179\LanChat): "
        if not exist "!CHAT_DIR!" (
            echo  [!] Still can't reach that path. Check your network share.
            pause
            exit /b
        )
    ) else (
        exit /b
    )
)

:: Create subfolders
if not exist "%CHAT_DIR%\msgs" mkdir "%CHAT_DIR%\msgs"
if not exist "%CHAT_DIR%\presence" mkdir "%CHAT_DIR%\presence"

:: Announce presence
echo %USERNAME%^|%COMPUTERNAME%^|%DATE% %TIME% > "%CHAT_DIR%\presence\%USERNAME%_%COMPUTERNAME%.txt"

title LAN Chat  ^|  %USERNAME%  ^|  %CHAT_DIR%
cls

:: Launch the sender and receiver as separate processes
start "" cmd /c ""%~dp0chat_receive.bat" "%CHAT_DIR%" "%USERNAME%""
start "" cmd /c ""%~dp0chat_send.bat" "%CHAT_DIR%" "%USERNAME%""

echo.
echo  [*] Chat started! Your name: %USERNAME%
echo  [*] Chat folder: %CHAT_DIR%
echo  [*] Two windows opened: one for reading, one for sending.
echo.
echo  Share the chat folder path with others on your WiFi.
echo  They must run chat.bat and point to the same folder.
echo.
echo  Press any key to close this launcher (chat windows stay open)...
pause >nul
exit /b
