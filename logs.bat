@echo off
setlocal enabledelayedexpansion

for /f "usebackq tokens=1,* delims==" %%a in ("%~dp0.env") do set "%%a=%%b"

set LOG=%GAME_DIR%\%LOG_REL%

if not exist "%LOG%" (
    echo Log file not found: %LOG%
    exit /b 1
)

if "%1"=="" (
    echo === Last 50 lines of %LOG_REL% ===
    powershell -Command "Get-Content \"%LOG%\" -Tail 50"
    goto :eof
)

if "%1"=="all" (
    type "%LOG%"
    goto :eof
)

if "%1"=="watch" (
    powershell -Command "Get-Content \"%LOG%\" -Wait"
    goto :eof
)

if "%1"=="errors" (
    findstr /i "ERROR WARNING FATAL" "%LOG%"
    goto :eof
)

if "%1"=="clear" (
    > "%LOG%" echo.
    echo Log cleared.
    goto :eof
)

if "%1"=="find" (
    if "%2"=="" (
        echo Usage: %~nx0 find ^<text^>
        exit /b 1
    )
    findstr /i /c:"%2" "%LOG%"
    goto :eof
)

echo Unknown command: %1
echo Usage: %~nx0 [all^|watch^|errors^|clear^|find ^<text^>]
exit /b 1
