@echo off
title Totally Legit Music Acquisition Machine
color 0a
setlocal enabledelayedexpansion
chcp 65001 >nul

:: ==============================================
:: WARNING AND DISCLAIMER
:: ==============================================
cls
echo ==============================================
echo                W A R N I N G
echo ==============================================
echo.
echo THIS SOFTWARE IS PROVIDED FOR EDUCATIONAL AND
echo PERSONAL USE ONLY.
echo.
echo CREATED FROM FREE OPEN-SOURCE COMPONENTS:
echo - yt-dlp (https://github.com/yt-dlp/yt-dlp)
echo - ffmpeg (https://ffmpeg.org)
echo.
echo I DO NOT PROFIT FROM THIS PROJECT.
echo MADE FOR PERSONAL USE AND EASE OF ACCESS.
echo.
echo USERS ARE RESPONSIBLE FOR:
echo - Complying with YouTube's Terms of Service
echo - Respecting copyright laws in their country
echo - Using content they have rights to download
echo.
echo PRESS ANY KEY TO ACCEPT RESPONSIBILITY
echo OR CLOSE THIS WINDOW TO EXIT.
echo ==============================================
pause >nul

:: Simple log folder creation
set "LOG_DIR=%~dp0log"
if not exist "%LOG_DIR%" mkdir "%LOG_DIR%" >nul 2>&1

:: Simple timestamp for session log
for /f "tokens=1-6 delims=/:- " %%a in ('echo %date% %time%') do (
    set "TIMESTAMP=%%a%%b%%c_%%d%%e%%f"
)
set "TIMESTAMP=%TIMESTAMP: =0%"
set "SESSION_LOG=%LOG_DIR%\session_%TIMESTAMP%.log"

:: Basic startup logging
echo ============================================== > "%SESSION_LOG%"
echo DISCLAIMER: Free open-source tool for personal use >> "%SESSION_LOG%"
echo Created from yt-dlp and ffmpeg >> "%SESSION_LOG%"
echo No profit generated from this project >> "%SESSION_LOG%"
echo Script started: %date% %time% >> "%SESSION_LOG%"
echo ============================================== >> "%SESSION_LOG%"

:MENU
cls
echo ==============================================
echo   Totally Legit Music Acquisition Machine
echo ==============================================
echo FREE OPEN-SOURCE TOOL - NO PROFIT GENERATED
echo.
echo 1. Download music
echo 2. Check for yt-dlp update
echo 3. View latest log file
echo 4. View disclaimer again
echo Q. Quit
echo.
set /p "CHOICE=Choose an option: "

if /i "%CHOICE%"=="Q" goto END
if "%CHOICE%"=="1" goto START
if "%CHOICE%"=="2" goto UPDATE
if "%CHOICE%"=="3" goto VIEWLOG
if "%CHOICE%"=="4" goto DISCLAIMER

echo Invalid choice. Try again.
pause
goto MENU

:DISCLAIMER
cls
echo ==============================================
echo                D I S C L A I M E R
echo ==============================================
echo.
echo THIS PROJECT USES:
echo - yt-dlp: Free open-source YouTube downloader
echo - ffmpeg: Free open-source multimedia framework
echo.
echo I DO NOT:
echo - Profit from this software
echo - Claim ownership of the underlying tools
echo - Provide warranty or support
echo.
echo THIS IS A PERSONAL PROJECT FOR:
echo - Educational purposes
echo - Personal convenience
echo - Learning batch scripting
echo.
echo Users must comply with local laws and ToS.
echo Press any key to continue...
pause >nul
goto MENU

:VIEWLOG
cls
echo Latest log files:
dir "%LOG_DIR%\*.log" /b 2>nul
echo.
set /p "VIEWLOG=Enter log filename to view (or press Enter to go back): "
if "%VIEWLOG%"=="" goto MENU
type "%LOG_DIR%\%VIEWLOG%" 2>nul
if errorlevel 1 echo Could not read log file.
echo.
pause
goto MENU

:UPDATE
cls
echo ==============================================
echo        CHECKING FOR YT-DLP UPDATES
echo ==============================================
echo Using free open-source yt-dlp from GitHub
echo.

set "YTDLP=%~dp0yt-dlp.exe"
if not exist "%YTDLP%" (
    echo [X] yt-dlp.exe is missing!
    echo Download from: https://github.com/yt-dlp/yt-dlp/releases
    pause
    goto MENU
)

echo Current version:
"%YTDLP%" --version
echo.
echo Checking for updates (free open-source tool)...
"%YTDLP%" -U
echo.
echo Update process completed.
pause
goto MENU

:START
cls
:: Basic config
set "OUTPUT_DIR=%~dp0Music"
set "YTDLP=%~dp0yt-dlp.exe"
set "FFMPEG=%~dp0ffmpeg.exe"

:: Check required files
if not exist "%YTDLP%" (
    echo [X] yt-dlp.exe is missing!
    echo Download from: https://github.com/yt-dlp/yt-dlp/releases
    pause
    goto MENU
)

if not exist "%FFMPEG%" (
    echo [X] ffmpeg.exe is missing!
    echo Download from: https://ffmpeg.org/download.html
    pause
    goto MENU
)

:: Get URL
echo ==============================================
echo          DOWNLOAD MUSIC FROM YOUTUBE
echo ==============================================
echo Using free open-source tools: yt-dlp + ffmpeg
echo.
set /p "URL=Enter YouTube URL: "
if "%URL%"=="" (
    echo No URL entered.
    pause
    goto MENU
)

:: Basic URL validation
echo %URL% | findstr /i "youtube.com youtu.be" >nul
if errorlevel 1 (
    echo This doesn't look like a YouTube URL.
    pause
    goto MENU
)

:: Ask about organization
echo.
set /p "ORGANIZE=Organize into playlist folders? (Y/N): "
if /i "%ORGANIZE%"=="Y" (
    set "USE_FOLDERS=YES"
) else (
    set "USE_FOLDERS=NO"
)

:: Create output directory
if not exist "%OUTPUT_DIR%" mkdir "%OUTPUT_DIR%" >nul 2>&1

:: Create download log
for /f "tokens=1-6 delims=/:- " %%a in ('echo %date% %time%') do (
    set "DL_TIMESTAMP=%%a%%b%%c_%%d%%e%%f"
)
set "DL_TIMESTAMP=%DL_TIMESTAMP: =0%"
set "DOWNLOAD_LOG=%LOG_DIR%\download_%DL_TIMESTAMP%.log"

echo ============================================== > "%DOWNLOAD_LOG%"
echo FREE OPEN-SOURCE TOOL - PERSONAL USE ONLY >> "%DOWNLOAD_LOG%"
echo Download started: %date% %time% >> "%DOWNLOAD_LOG%"
echo URL: %URL% >> "%DOWNLOAD_LOG%"
echo ============================================== >> "%DOWNLOAD_LOG%"

:: Download with REAL-TIME PROGRESS DISPLAY
cls
echo ==============================================
echo   DOWNLOADING - LIVE PROGRESS
echo ==============================================
echo URL: %URL%
echo Log file: %DOWNLOAD_LOG%
echo.
echo Starting download with live progress...
echo.

:: Create a temporary file to track progress
set "PROGRESS_FILE=%TEMP%\ytdlp_progress.tmp"

:: Start the download in a way that shows progress
if "%USE_FOLDERS%"=="YES" (
    "%YTDLP%" ^
        --extract-audio ^
        --audio-format mp3 ^
        --embed-thumbnail ^
        --add-metadata ^
        --newline ^
        --progress ^
        --console-title ^
        --output "%OUTPUT_DIR%\%%(playlist_title)s\%%(title)s.%%(ext)s" ^
        --output "%OUTPUT_DIR%\%%(title)s.%%(ext)s" ^
        "%URL%" > "%PROGRESS_FILE%" 2>&1
) else (
    "%YTDLP%" ^
        --extract-audio ^
        --audio-format mp3 ^
        --embed-thumbnail ^
        --add-metadata ^
        --newline ^
        --progress ^
        --console-title ^
        --output "%OUTPUT_DIR%\%%(title)s.%%(ext)s" ^
        "%URL%" > "%PROGRESS_FILE%" 2>&1
)

:: Monitor the progress file and display updates
echo [STATUS] Initializing download...
set "LAST_SIZE=0"
set "UPDATE_COUNT=0"

:MONITOR_LOOP
timeout /t 1 /nobreak >nul

:: Check if download is complete
tasklist /fi "imagename eq yt-dlp.exe" | findstr "yt-dlp.exe" >nul
if errorlevel 1 goto DOWNLOAD_COMPLETE

:: Read the last line of progress file
for /f "usebackq delims=" %%i in ("%PROGRESS_FILE%") do set "LAST_LINE=%%i"

:: Display progress information
cls
echo ==============================================
echo   DOWNLOADING - LIVE PROGRESS
echo ==============================================
echo URL: %URL%
echo Log file: %DOWNLOAD_LOG%
echo Last update: %time%
echo.
echo Current Status:
echo.

:: Show different types of progress information
if not "!LAST_LINE!"=="" (
    echo !LAST_LINE!
) else (
    echo Download in progress... Please wait
)

echo.
echo Processing stages:
echo - Downloading audio
echo - Converting to MP3
echo - Adding metadata
echo - Embedding thumbnail
echo.
echo Note: Large files or playlists may take several minutes
echo Press Ctrl+C to cancel (not recommended)
echo ==============================================

set /a "UPDATE_COUNT+=1"
goto MONITOR_LOOP

:DOWNLOAD_COMPLETE
:: Wait a moment for final output to be written
timeout /t 2 /nobreak >nul

:: Copy the progress to the main log file
type "%PROGRESS_FILE%" >> "%DOWNLOAD_LOG%" 2>nul
del "%PROGRESS_FILE%" 2>nul

:: Check if download was successful
findstr /i "error fail fatal" "%DOWNLOAD_LOG%" >nul
if not errorlevel 1 (
    goto DOWNLOAD_FAILED
)

findstr /i "100% completed" "%DOWNLOAD_LOG%" >nul
if errorlevel 1 (
    goto DOWNLOAD_FAILED
)

goto DOWNLOAD_SUCCESS

:DOWNLOAD_FAILED
cls
echo ==============================================
echo   DOWNLOAD ISSUES DETECTED
echo ==============================================
echo.
echo The download encountered issues. 
echo Check the log file for details: %DOWNLOAD_LOG%
echo.
echo Trying alternative method without thumbnail embedding...
echo.

:: Try alternative method
if "%USE_FOLDERS%"=="YES" (
    "%YTDLP%" ^
        --extract-audio ^
        --audio-format mp3 ^
        --add-metadata ^
        --output "%OUTPUT_DIR%\%%(playlist_title)s\%%(title)s.%%(ext)s" ^
        --output "%OUTPUT_DIR%\%%(title)s.%%(ext)s" ^
        "%URL%" >> "%DOWNLOAD_LOG%" 2>&1
) else (
    "%YTDLP%" ^
        --extract-audio ^
        --audio-format mp3 ^
        --add-metadata ^
        --output "%OUTPUT_DIR%\%%(title)s.%%(ext)s" ^
        "%URL%" >> "%DOWNLOAD_LOG%" 2>&1
)

if errorlevel 1 (
    echo [X] Download failed completely. Check log file.
    pause
    goto MENU
)

:DOWNLOAD_SUCCESS
:: Show final results
cls
echo ==============================================
echo   DOWNLOAD COMPLETED SUCCESSFULLY!
echo ==============================================
echo.
echo Summary:
echo.

:: Extract final file info from log
for /f "tokens=*" %%i in ('findstr /i "Destination:" "%DOWNLOAD_LOG%"') do (
    set "OUTPUT_FILE=%%i"
)
for /f "tokens=*" %%i in ('findstr /i "100% of" "%DOWNLOAD_LOG%"') do (
    set "SIZE_INFO=%%i"
)

if defined OUTPUT_FILE (
    echo File: !OUTPUT_FILE:Destination:=!
) else (
    echo Files saved to: %OUTPUT_DIR%
)

if defined SIZE_INFO (
    echo Size: !SIZE_INFO!
)

echo.
if "%USE_FOLDERS%"=="YES" (
    echo Organization: Playlists in folders, singles in main folder
) else (
    echo Organization: All files in main Music folder
)

echo.
echo Log file: %DOWNLOAD_LOG%
echo.
echo Process completed at: %time%
echo ==============================================
echo.
pause
goto MENU

:END
cls
echo ==============================================
echo          THANK YOU FOR USING
echo   TOTALLY LEGIT MUSIC ACQUISITION MACHINE
echo ==============================================
echo.
echo Free open-source tool made for personal use.
echo Components: yt-dlp + ffmpeg (both free)
echo.
echo No profit generated from this project.
echo Made for education and personal convenience.
echo.
pause
exit