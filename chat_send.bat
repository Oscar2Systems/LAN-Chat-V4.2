@echo off
:: ============================================================
::  SENDER - Accepts input and writes messages to shared folder
:: ============================================================
setlocal EnableDelayedExpansion

set "CHAT_DIR=%~1"
set "USERNAME=%~2"

title [SENDING]  LAN Chat  ^|  %USERNAME%
color 0B
cls

echo  --------------------------------------------------------
echo   LAN CHAT  --  SEND  --  You are: %USERNAME%
echo  --------------------------------------------------------
echo   Type a message and press ENTER to send.
echo   Commands:  /who    - list online users
echo              /clear  - clear this send window
echo              /quit   - leave chat
echo  --------------------------------------------------------
echo.

:input_loop
    set "MSG="
    set /p "MSG= %USERNAME% > "

    :: Skip empty
    if "!MSG!"=="" goto input_loop

    :: Handle commands
    if /i "!MSG!"=="/quit" goto quit
    if /i "!MSG!"=="/who"  goto who
    if /i "!MSG!"=="/clear" goto clear_screen

    :: Build timestamp: HHMMSS for filename uniqueness + display
    :: Use wmic for reliable time parsing
    for /f "tokens=1-4 delims=:., " %%a in ("%TIME%") do (
        set "HH=%%a"
        set "MM=%%b"
        set "SS=%%c"
    )
    :: Remove leading space from single-digit hours
    set "HH=!HH: =0!"

    :: Build sortable filename: YYYYMMDD_HHMMSSMMM_USER
    for /f "tokens=1-3 delims=/ " %%a in ("%DATE%") do (
        set "D1=%%a"
        set "D2=%%b"
        set "D3=%%c"
    )
    :: Attempt to form YYYYMMDD (may vary by locale; fallback gracefully)
    set "DATESTAMP=%D3%%D1%%D2%"
    set "DATESTAMP=!DATESTAMP: =0!"

    :: Random suffix to avoid collisions from multiple senders
    set /a "RAND=!RANDOM! %% 9999"
    set "FILENAME=!DATESTAMP!_!HH!!MM!!SS!_!RAND!_!USERNAME!.msg"

    :: Write message file: TIMESTAMP|SENDER|MESSAGE
    echo !HH!:!MM!:!SS!^|%USERNAME%^|!MSG! > "%CHAT_DIR%\msgs\!FILENAME!"

    if errorlevel 1 (
        echo  [ERR] Could not write to chat folder. Check network connection.
    ) else (
        echo  [Sent]
    )
    goto input_loop

:who
    echo.
    echo  -- Online Users --
    for /f "delims=" %%F in ('dir /b "%CHAT_DIR%\presence\*.txt" 2^>nul') do (
        for /f "tokens=1,2 delims=|" %%A in ('type "%CHAT_DIR%\presence\%%F"') do (
            echo    * %%A  ^(%%B^)
        )
    )
    echo  ------------------
    echo.
    goto input_loop

:clear_screen
    cls
    echo  --------------------------------------------------------
    echo   LAN CHAT  --  SEND  --  You are: %USERNAME%
    echo  --------------------------------------------------------
    echo.
    goto input_loop

:quit
    :: Remove presence file
    del "%CHAT_DIR%\presence\%USERNAME%_%COMPUTERNAME%.txt" 2>nul
    echo.
    echo  [*] You have left the chat. Goodbye, %USERNAME%!
    timeout /t 2 /nobreak >nul
    exit /b
