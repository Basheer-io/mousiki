@echo off
setlocal EnableDelayedExpansion
chcp 65001 >nul
title Mousiki
cd /d "%~dp0"

rem ---------------------------------------------------------------
rem  Mousiki launcher (Windows)
rem  1. Re-opens itself inside Windows Terminal when available, because the
rem     old console window has no braille / box-drawing glyphs (garbled UI).
rem  2. Puts the install folder (and .\bin) on PATH for this session so the
rem     bundled ffmpeg.exe / ffprobe.exe are found.
rem  3. Points mousiki at the bundled yt-dlp.exe.
rem ---------------------------------------------------------------

if not exist "%~dp0mousiki.exe" (
    echo [Mousiki] mousiki.exe not found next to this launcher.
    echo [Mousiki] Re-run the installer, or put mousiki.exe in this folder.
    pause
    exit /b 1
)

rem --- relaunch in Windows Terminal (only once; flag passed as argument) ---
if /i "%~1"=="--in-wt" goto :run
if defined WT_SESSION goto :run
where wt.exe >nul 2>&1
if not errorlevel 1 (
    start "" wt.exe -d "%~dp0." "%~f0" --in-wt
    exit /b 0
)
echo [Mousiki] tip: install Windows Terminal for a correct display:
echo [Mousiki]      winget install Microsoft.WindowsTerminal
echo.

:run
set "PATH=%~dp0;%~dp0bin;%PATH%"
if exist "%~dp0yt-dlp.exe" set "MOUSIKI_YTDLP_PATH=%~dp0yt-dlp.exe"

where ffmpeg >nul 2>&1
if errorlevel 1 (
    echo [Mousiki] ffmpeg not found - online streaming will not work.
    echo [Mousiki] Fix: right-click Fix-Mousiki.ps1 ^> Run with PowerShell
    echo [Mousiki]  or: winget install Gyan.FFmpeg   ^(then open a NEW window^)
    echo.
)

"%~dp0mousiki.exe"
set "RC=%errorlevel%"
if not "%RC%"=="0" (
    echo.
    echo [Mousiki] exited with code %RC%.
    echo [Mousiki] For a report, run:  powershell -ExecutionPolicy Bypass -File Fix-Mousiki.ps1 -Diagnose
    pause
)
endlocal
