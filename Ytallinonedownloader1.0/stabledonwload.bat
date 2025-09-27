@echo off
title Totally Legit Music Acquisition Machine
color 0a
setlocal enabledelayedexpansion
chcp 65001 >nul

:: Create log folder at startup
set "SCRIPT_DIR=%~dp0"
set "LOG_DIR=%SCRIPT_DIR%log"
if not exist "%LOG_DIR%" mkdir "%LOG_DIR%" >nul 2>&1

:: Create main session log file immediately
for /f "tokens=1-6 delims=/:- " %%a in ('echo %date% %time%') do (
    set "SESSION_TIMESTAMP=%%a%%b%%c_%%d%%e%%f"
)
set "SESSION_TIMESTAMP=%SESSION_TIMESTAMP: =0%"
set "SESSION_LOG=%LOG_DIR%\session_%SESSION_TIMESTAMP%.log"

:: Start main session logging
echo ============================================== > "%SESSION_LOG%"
echo TOTALLY LEGIT MUSIC ACQUISITION MACHINE >> "%SESSION_LOG%"
echo Session started: %date% %time% >> "%SESSION_LOG%"
echo Script directory: %SCRIPT_DIR% >> "%SESSION_LOG%"
echo Log directory: %LOG_DIR% >> "%SESSION_LOG%"
echo ============================================== >> "%SESSION_LOG%"
echo. >> "%SESSION_LOG%"

:: Log initial system checks
echo [SYSTEM] Checking for required files... >> "%SESSION_LOG%"
set "YTDLP=%~dp0yt-dlp.exe"
set "FFMPEG=%~dp0ffmpeg.exe"

if exist "%YTDLP%" (
    echo [SYSTEM] yt-dlp.exe found >> "%SESSION_LOG%"
) else (
    echo [SYSTEM] yt-dlp.exe MISSING >> "%SESSION_LOG%"
)

if exist "%FFMPEG%" (
    echo [SYSTEM] ffmpeg.exe found >> "%SESSION_LOG%"
) else (
    echo [SYSTEM] ffmpeg.exe MISSING >> "%SESSION_LOG%"
)

echo [SYSTEM] Initial checks completed >> "%SESSION_LOG%"
echo. >> "%SESSION_LOG%"

:MENU
echo [MENU] Displaying main menu >> "%SESSION_LOG%"
cls
echo ==============================================
echo   Totally Legit Music Acquisition Machine
echo ==============================================
echo 1. Download music
echo 2. Check for yt-dlp update
echo 3. View latest log file
echo 4. View session log
echo Q. Quit
echo.
set /p "CHOICE=Choose an option: "

echo [MENU] User choice: !CHOICE! >> "%SESSION_LOG%"

if /i "!CHOICE!"=="Q" goto END
if "!CHOICE!"=="1" goto START
if "!CHOICE!"=="2" goto UPDATE
if "!CHOICE!"=="3" goto VIEWLOG
if "!CHOICE!"=="4" goto VIEWSESSION

echo [MENU] Invalid choice: !CHOICE! >> "%SESSION_LOG%"
echo Invalid choice. Try again.
pause
goto MENU

:VIEWSESSION
cls
echo Current session log: %SESSION_LOG%
echo.
echo Contents:
echo ==============================================
type "%SESSION_LOG%" 2>nul
if errorlevel 1 (
    echo Could not read session log file.
)
echo ==============================================
echo.
pause
goto MENU

:VIEWLOG
cls
echo Latest download log files in: %LOG_DIR%
echo.
dir "%LOG_DIR%\download_*.log" /b /od 2>nul | findstr /i ".log" >nul
if errorlevel 1 (
    echo No download log files found yet.
    echo [LOGVIEW] No download logs found >> "%SESSION_LOG%"
    pause
    goto MENU
)

for /f "delims=" %%i in ('dir "%LOG_DIR%\download_*.log" /b /od 2^>nul') do set "LATEST_LOG=%%i"
echo Most recent download log: !LATEST_LOG!
echo [LOGVIEW] Viewing log: !LATEST_LOG! >> "%SESSION_LOG%"
echo.
echo Contents:
echo ==============================================
type "%LOG_DIR%\!LATEST_LOG!" 2>nul
if errorlevel 1 (
    echo Could not read log file.
    echo [LOGVIEW] Failed to read log file >> "%SESSION_LOG%"
)
echo ==============================================
echo.
pause
goto MENU

:UPDATE
cls
echo [UPDATE] Starting update check >> "%SESSION_LOG%"
echo Checking for yt-dlp updates...
echo.

if not exist "%YTDLP%" (
    echo [X] yt-dlp.exe is missing. Can't update what doesn't exist!
    echo     Download it from: https://github.com/yt-dlp/yt-dlp/releases
    echo [UPDATE] yt-dlp.exe missing - cannot update >> "%SESSION_LOG%"
    pause
    goto MENU
)

echo Current version:
"%YTDLP%" --version
echo [UPDATE] Current version check >> "%SESSION_LOG%"

echo.
echo Checking for updates...
echo.
echo [UPDATE] Running yt-dlp -U >> "%SESSION_LOG%"

"%YTDLP%" -U

if errorlevel 1 (
    echo.
    echo [!] Update check failed. Possible reasons:
    echo     - No internet connection
    echo     - GitHub is down (again)
    echo     - The universe is conspiring against you
    echo [UPDATE] Update check FAILED with errorlevel !errorlevel! >> "%SESSION_LOG%"
) else (
    echo.
    echo Update process completed.
    echo [UPDATE] Update completed successfully >> "%SESSION_LOG%"
)

echo.
pause
goto MENU

:START
cls
echo [DOWNLOAD] Starting download process >> "%SESSION_LOG%"
:: CONFIG
set "OUTPUT_DIR=%~dp0Music"

:: CHECK yt-dlp
if not exist "%YTDLP%" (
    echo [X] yt-dlp.exe is missing. Did you think I was psychic?
    echo     Download it from: https://github.com/yt-dlp/yt-dlp/releases
    echo [DOWNLOAD] yt-dlp.exe missing - aborting >> "%SESSION_LOG%"
    pause
    goto MENU
)

:: CHECK ffmpeg
if not exist "%FFMPEG%" (
    echo [X] ffmpeg.exe is missing. That's like trying to toast bread with a flashlight.
    echo     Get it from: https://ffmpeg.org/download.html
    echo [DOWNLOAD] ffmpeg.exe missing - aborting >> "%SESSION_LOG%"
    pause
    goto MENU
)

:: QUICK VERSION CHECK (with option to skip update)
echo Checking yt-dlp version...
"%YTDLP%" --version
echo [DOWNLOAD] Current yt-dlp version checked >> "%SESSION_LOG%"
echo.
set /p "UPDATE_NOW=Want to check for updates before downloading? (Y/N): "
echo [DOWNLOAD] Update check choice: !UPDATE_NOW! >> "%SESSION_LOG%"

if /i "!UPDATE_NOW!"=="Y" (
    echo.
    echo [DOWNLOAD] Running pre-download update >> "%SESSION_LOG%"
    "%YTDLP%" -U
    echo.
    pause
    cls
)

:: ASK URL - FIXED: Use proper escaping for special characters
:RETRY_URL
set "URL="
set /p "URL=Paste your YouTube link here: "
if /i "!URL!"=="Q" goto MENU
if "!URL!"=="" (
    echo Really? "You gave me nothing. Not even a fake link."
    echo [DOWNLOAD] User entered empty URL >> "%SESSION_LOG%"
    pause
    goto MENU
)

:: FIX: Properly escape the URL for batch file processing
set "ESCAPED_URL=!URL:&=^&!"

:: BASIC LINK CHECK - FIXED: Use escaped URL
echo !ESCAPED_URL! | findstr /i "youtube.com youtu.be" >nul
if errorlevel 1 (
    echo Really? "!URL!" - that doesn't even look like a YouTube link.
    echo I asked for music, not mystery meat.
    echo [DOWNLOAD] Invalid URL format: !URL! >> "%SESSION_LOG%"
    pause
    goto MENU
)

:: ASK ABOUT FOLDER ORGANIZATION
echo.
set /p "ORGANIZE=Do you want to organize music into album/playlist folders? (Y/N): "
if /i "!ORGANIZE!"=="Y" (
    set "FOLDER_OPTION=1"
    echo [DOWNLOAD] User chose to organize by folders >> "%SESSION_LOG%"
    echo Cool! Playlists will be saved in their own folders.
    echo Single videos will go directly to the Music folder.
) else (
    set "FOLDER_OPTION=0"
    echo [DOWNLOAD] User chose no folder organization >> "%SESSION_LOG%"
    echo OK! All music will go directly to the Music folder.
)
echo.

:: CREATE FOLDER
if not exist "%OUTPUT_DIR%" (
    mkdir "%OUTPUT_DIR%" || (
        echo [X] Could not create output folder. Are you running this from a floppy disk?
        echo [DOWNLOAD] Failed to create output directory >> "%SESSION_LOG%"
        pause
        goto MENU
    )
    echo [DOWNLOAD] Created output directory: %OUTPUT_DIR% >> "%SESSION_LOG%"
)

:: Create timestamp for download log file
for /f "tokens=1-6 delims=/:- " %%a in ('echo %date% %time%') do (
    set "DOWNLOAD_TIMESTAMP=%%a%%b%%c_%%d%%e%%f"
)
set "DOWNLOAD_TIMESTAMP=%DOWNLOAD_TIMESTAMP: =0%"
set "DOWNLOAD_LOG=%LOG_DIR%\download_%DOWNLOAD_TIMESTAMP%.log"

:: START DOWNLOAD LOGGING
echo ============================================== > "%DOWNLOAD_LOG%"
echo Download started: %date% %time% >> "%DOWNLOAD_LOG%"
echo YouTube URL: !URL! >> "%DOWNLOAD_LOG%"
echo Output directory: %OUTPUT_DIR% >> "%DOWNLOAD_LOG%"
echo Folder organization: !FOLDER_OPTION! >> "%DOWNLOAD_LOG%"
echo Session log: %SESSION_LOG% >> "%DOWNLOAD_LOG%"
echo ============================================== >> "%DOWNLOAD_LOG%"
echo. >> "%DOWNLOAD_LOG%"

echo [DOWNLOAD] Starting download - log: %DOWNLOAD_LOG% >> "%SESSION_LOG%"
echo [DOWNLOAD] Folder option: !FOLDER_OPTION! >> "%SESSION_LOG%"

:: DOWNLOAD WITH LOGGING
echo Starting download...
echo Download log: %DOWNLOAD_LOG%
echo Session log: %SESSION_LOG%
echo.

:: Set output template based on folder organization choice
if "!FOLDER_OPTION!"=="1" (
    echo [COMMAND] Using folder organization >> "%DOWNLOAD_LOG%"
    set "OUTPUT_TEMPLATE=%OUTPUT_DIR%\%%(playlist_title)s\%%(title)s.%%(ext)s"
    set "OUTPUT_TEMPLATE_ALT=%OUTPUT_DIR%\%%(title)s.%%(ext)s"
) else (
    echo [COMMAND] Using flat organization >> "%DOWNLOAD_LOG%"
    set "OUTPUT_TEMPLATE=%OUTPUT_DIR%\%%(title)s.%%(ext)s"
    set "OUTPUT_TEMPLATE_ALT=%OUTPUT_DIR%\%%(title)s.%%(ext)s"
)

echo [COMMAND] yt-dlp started >> "%DOWNLOAD_LOG%"
echo [COMMAND] Output template: !OUTPUT_TEMPLATE! >> "%DOWNLOAD_LOG%"
echo [COMMAND] "%YTDLP%" --extract-audio --audio-format mp3 --embed-thumbnail --add-metadata --output "!OUTPUT_TEMPLATE!" --output "!OUTPUT_TEMPLATE_ALT!" "!URL!" >> "%DOWNLOAD_LOG%"
echo. >> "%DOWNLOAD_LOG%"

:: Run the command with appropriate output template
if "!FOLDER_OPTION!"=="1" (
    "%YTDLP%" ^
        --extract-audio ^
        --audio-format mp3 ^
        --embed-thumbnail ^
        --add-metadata ^
        --socket-timeout 60 ^
        --retries 3 ^
        --fragment-retries 3 ^
        --file-access-retries 3 ^
        --output "%OUTPUT_DIR%\%%(playlist_title)s\%%(title)s.%%(ext)s" ^
        --output "%OUTPUT_DIR%\%%(title)s.%%(ext)s" ^
        "!URL!" >> "%DOWNLOAD_LOG%" 2>&1
) else (
    "%YTDLP%" ^
        --extract-audio ^
        --audio-format mp3 ^
        --embed-thumbnail ^
        --add-metadata ^
        --socket-timeout 60 ^
        --retries 3 ^
        --fragment-retries 3 ^
        --file-access-retries 3 ^
        --output "%OUTPUT_DIR%\%%(title)s.%%(ext)s" ^
        "!URL!" >> "%DOWNLOAD_LOG%" 2>&1
)

set "DOWNLOAD_ERROR=%errorlevel%"

echo. >> "%DOWNLOAD_LOG%"
echo [EXIT CODE] !DOWNLOAD_ERROR! >> "%DOWNLOAD_LOG%"
echo ============================================== >> "%DOWNLOAD_LOG%"

echo [DOWNLOAD] yt-dlp exit code: !DOWNLOAD_ERROR! >> "%SESSION_LOG%"

if !DOWNLOAD_ERROR! neq 0 (
    echo.
    echo [X] Download had issues. Check log file for details: %DOWNLOAD_LOG%
    echo [DOWNLOAD] Primary method had issues, trying alternative >> "%SESSION_LOG%"
    echo.
    echo Trying alternative method without thumbnail embedding...
    echo.
    
    echo [ALTERNATIVE COMMAND] Trying without thumbnail embedding >> "%DOWNLOAD_LOG%"
    if "!FOLDER_OPTION!"=="1" (
        "%YTDLP%" ^
            --extract-audio ^
            --audio-format mp3 ^
            --add-metadata ^
            --socket-timeout 60 ^
            --retries 3 ^
            --fragment-retries 3 ^
            --file-access-retries 3 ^
            --output "%OUTPUT_DIR%\%%(playlist_title)s\%%(title)s.%%(ext)s" ^
            --output "%OUTPUT_DIR%\%%(title)s.%%(ext)s" ^
            "!URL!" >> "%DOWNLOAD_LOG%" 2>&1
    ) else (
        "%YTDLP%" ^
            --extract-audio ^
            --audio-format mp3 ^
            --add-metadata ^
            --socket-timeout 60 ^
            --retries 3 ^
            --fragment-retries 3 ^
            --file-access-retries 3 ^
            --output "%OUTPUT_DIR%\%%(title)s.%%(ext)s" ^
            "!URL!" >> "%DOWNLOAD_LOG%" 2>&1
    )
    
    set "ALT_ERROR=%errorlevel%"
    echo [ALTERNATIVE EXIT CODE] !ALT_ERROR! >> "%DOWNLOAD_LOG%"
    echo [DOWNLOAD] Alternative method exit code: !ALT_ERROR! >> "%SESSION_LOG%"
    
    if !ALT_ERROR! equ 0 (
        echo Alternative method succeeded!
        echo [SUCCESS] Alternative method worked >> "%DOWNLOAD_LOG%"
        echo [DOWNLOAD] Alternative method SUCCESS >> "%SESSION_LOG%"
    ) else (
        echo [X] Both methods had issues. Please check the log file.
        echo [FAILURE] Both methods failed >> "%DOWNLOAD_LOG%"
        echo [DOWNLOAD] All download methods had issues >> "%SESSION_LOG%"
        echo.
        echo Download log: %DOWNLOAD_LOG%
        echo Session log: %SESSION_LOG%
        echo.
        echo Note: Sometimes large playlists take time. Check the log file for progress.
        pause
        goto MENU
    )
)

:: SUCCESS MESSAGE
echo.
echo ==============================================
echo Download completed successfully!
echo.
if "!FOLDER_OPTION!"=="1" (
    echo Files organized in: %OUTPUT_DIR%
    echo Playlists are in their own folders.
    echo Single videos are in the main Music folder.
) else (
    echo All files saved in: %OUTPUT_DIR%
)
echo.
echo Download log: %DOWNLOAD_LOG%
echo Session log: %SESSION_LOG%
echo ==============================================
echo.
echo [SUCCESS] Download completed >> "%DOWNLOAD_LOG%"
echo [DOWNLOAD] Download completed SUCCESSFULLY >> "%SESSION_LOG%"
pause
goto MENU

:END
cls
echo [SESSION] User quit application >> "%SESSION_LOG%"
echo Goodbye. Go enjoy your illegally acquired tunes. Just kidding. Sort of.
echo Session log: %SESSION_LOG%
pause
exit /b