@echo off
chcp 65001 > NUL
set CURL_CMD=C:\Windows\System32\curl.exe -kL
set PS_CMD=PowerShell -Version 5.1 -NoProfile -ExecutionPolicy Bypass
set EASY_UV_DIR=%~dp0
set PORTABLE_UV_VERSION=0.13.10
set VERUP=0

@REM Check System uv
where /Q uv
if %ERRORLEVEL% equ 0 (
    call :CHECK_UV_VERSION uv
    if not errorlevel 1 goto :EASY_UV_FOUND
)

@REM Check EasyTools uv
if exist "%~dp0env\uv.exe" (
    call :CHECK_UV_VERSION "%~dp0env\uv.exe"
    if not errorlevel 1 goto :EASY_UV_READY
    set VERUP=1
)

setlocal enabledelayedexpansion
if not exist "%~dp0env\" ( mkdir "%~dp0env" )
echo https://github.com/astral-sh/uv

echo %CURL_CMD% -o %~dp0env\uv-x86_64-pc-windows-msvc.zip https://releases.astral.sh/github/uv/releases/download/!PORTABLE_UV_VERSION!/uv-x86_64-pc-windows-msvc.zip
%CURL_CMD% -o %~dp0env\uv-x86_64-pc-windows-msvc.zip https://releases.astral.sh/github/uv/releases/download/!PORTABLE_UV_VERSION!/uv-x86_64-pc-windows-msvc.zip
if !ERRORLEVEL! neq 0 ( pause & endlocal & exit /b 1 )

echo %PS_CMD% Expand-Archive -Path %~dp0env\uv-x86_64-pc-windows-msvc.zip -DestinationPath "%~dp0env" -Force
%PS_CMD% Expand-Archive -Path %~dp0env\uv-x86_64-pc-windows-msvc.zip -DestinationPath "%~dp0env" -Force
if !ERRORLEVEL! neq 0 ( pause & endlocal & exit /b 1 )

echo del %~dp0env\uv-x86_64-pc-windows-msvc.zip
del %~dp0env\uv-x86_64-pc-windows-msvc.zip
if !ERRORLEVEL! neq 0 ( pause & endlocal & exit /b 1 )
endlocal

call :CHECK_UV_VERSION "%~dp0env\uv.exe"
if errorlevel 1 (
    echo "[Error] uv %PORTABLE_UV_VERSION% could not be installed. Please install it manually."
    pause & exit /b 1
)

:EASY_UV_READY
set "PATH=%EASY_UV_DIR%env;%PATH%"
set UV_CACHE_DIR=%EASY_UV_DIR%env\cache
set UV_PYTHON_INSTALL_DIR=%EASY_UV_DIR%env\python
set UV_TOOL_DIR=%EASY_UV_DIR%env\tools

if "%VERUP%"=="1" ( uv cache prune )

goto :EASY_UV_FOUND

:CHECK_UV_VERSION
set "UV_VERSION="
for /f "tokens=2" %%V in ('"%~1" --version 2^>NUL') do set "UV_VERSION=%%V"
if not defined UV_VERSION exit /b 1
%PS_CMD% -Command "try { if ([version]'%UV_VERSION%' -ge [version]'%PORTABLE_UV_VERSION%') { exit 0 } else { exit 1 } } catch { exit 1 }"
exit /b %ERRORLEVEL%

:EASY_UV_FOUND