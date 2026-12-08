@echo off
chcp 65001 > NUL

call %~dp0Git_SetPath.bat
if %ERRORLEVEL% neq 0 ( exit /b 1 )

set GIT_CLONE_OR_PULL_URL=%~1
echo.
echo %GIT_CLONE_OR_PULL_URL%

if "%~3"=="" (
    for /f "tokens=*" %%i in ("%GIT_CLONE_OR_PULL_URL%") do set GIT_CLONE_OR_PULL_DIR=%%~nxi
) else (
    set "GIT_CLONE_OR_PULL_DIR=%~3"
)

for /f "delims=" %%i in ('git -C %GIT_CLONE_OR_PULL_DIR% config --get remote.origin.url') do set "REMOTE_ORIGIN_URL=%%i"

set BRANCH_NAME=%2
if exist %GIT_CLONE_OR_PULL_DIR%\ (
	setlocal enabledelayedexpansion
	if "%GIT_CLONE_OR_PULL_URL%"=="%REMOTE_ORIGIN_URL%" (
		if "%BRANCH_NAME%" neq "" (
			echo git -C %GIT_CLONE_OR_PULL_DIR% switch -f %BRANCH_NAME% --quiet
			git -C %GIT_CLONE_OR_PULL_DIR% switch -f %BRANCH_NAME% --quiet
		)

		echo git -C %GIT_CLONE_OR_PULL_DIR% pull
		git -C %GIT_CLONE_OR_PULL_DIR% pull
		if !ERRORLEVEL! neq 0 (
			echo git -C %GIT_CLONE_OR_PULL_DIR% fetch --force origin
			git -C %GIT_CLONE_OR_PULL_DIR% fetch --force origin
			if !ERRORLEVEL! neq 0 ( pause & endlocal & exit /b 1 )

			echo git -C %GIT_CLONE_OR_PULL_DIR% reset --hard origin/!BRANCH_NAME!
			git -C %GIT_CLONE_OR_PULL_DIR% reset --hard origin/!BRANCH_NAME!
			if !ERRORLEVEL! neq 0 ( pause & endlocal & exit /b 1 )
		)
		endlocal & exit /b 0
	) else (
		echo rmdir /S /Q %GIT_CLONE_OR_PULL_DIR%
		rmdir /S /Q %GIT_CLONE_OR_PULL_DIR%
		if !ERRORLEVEL! neq 0 ( pause & endlocal & exit /b 1 )
	)
	endlocal
)

if "%BRANCH_NAME%" neq "" (
    echo git clone -b %BRANCH_NAME% %GIT_CLONE_OR_PULL_URL% .\%GIT_CLONE_OR_PULL_DIR%
    git clone -b %BRANCH_NAME% %GIT_CLONE_OR_PULL_URL% .\%GIT_CLONE_OR_PULL_DIR%
) else (
    echo git clone %GIT_CLONE_OR_PULL_URL% .\%GIT_CLONE_OR_PULL_DIR%
    git clone %GIT_CLONE_OR_PULL_URL% .\%GIT_CLONE_OR_PULL_DIR%
)
if %ERRORLEVEL% neq 0 ( pause & exit /b 1 )
