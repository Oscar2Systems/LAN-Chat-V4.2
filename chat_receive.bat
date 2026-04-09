@echo off
:: ============================================================
::  RECEIVER - Polls the shared folder and displays new messages
:: ============================================================
setlocal EnableDelayedExpansion

set "CHAT_DIR=%~1"
set "USERNAME=%~2"
set "LAST_FILE="
set "POLL_INTERVAL=2"

title [READING]  LAN Chat  ^|  %USERNAME%
color 0A
cls

echo  --------------------------------------------------------
echo   LAN CHAT  --  MESSAGES  --  Connected as: %USERNAME%
echo  --------------------------------------------------------
echo   Type your messages in the SEND window.
echo   New messages appear here automatically every %POLL_INTERVAL% sec.
echo  --------------------------------------------------------
echo.

:: Show who is online
call :show_presence

echo.
echo  [Live feed starting...]
echo.

:loop
    :: Get all message files sorted by name (timestamp-based names)
    set "FOUND_NEW=0"
    for /f "delims=" %%F in ('dir /b /od "%CHAT_DIR%\msgs\*.msg" 2^>nul') do (
        set "FPATH=%CHAT_DIR%\msgs\%%F"
        if "%%F" NEQ "!LAST_FILE!" (
            :: Only print files newer than last seen
            if "%%F" GTR "!LAST_FILE!" (
                call :print_message "!FPATH!"
                set "LAST_FILE=%%F"
                set "FOUND_NEW=1"
            )
        )
    )

    :: Update presence display every ~10 seconds (every 5 polls)
    set /a "TICK=!TICK!+1"
    if !TICK! GEQ 5 (
        set "TICK=0"
        :: Refresh own presence heartbeat
        echo %USERNAME%^|%COMPUTERNAME%^|%DATE% %TIME% > "%CHAT_DIR%\presence\%USERNAME%_%COMPUTERNAME%.txt"
    )

    timeout /t %POLL_INTERVAL% /nobreak >nul
    goto loop

:print_message
    set "MSGFILE=%~1"
    :: Read line by line (format: TIMESTAMP|SENDER|MESSAGE)
    for /f "usebackq tokens=1,2,* delims=|" %%A in ("%MSGFILE%") do (
        set "MSGTIME=%%A"
        set "MSGSENDER=%%B"
        set "MSGBODY=%%C"

        if "!MSGSENDER!"=="%USERNAME%" (
            :: Own messages in different color via echo trick
            echo  [!MSGTIME!]  YOU ^> !MSGBODY!
        ) else (
            echo  [!MSGTIME!]  !MSGSENDER! ^> !MSGBODY!
        )
    )
    exit /b

:show_presence
    echo  -- Online Users --
    for /f "delims=" %%F in ('dir /b "%CHAT_DIR%\presence\*.txt" 2^>nul') do (
        for /f "tokens=1,2 delims=|" %%A in ('type "%CHAT_DIR%\presence\%%F"') do (
            echo    * %%A  (%%B)
        )
    )
    echo  ------------------
    exit /b
