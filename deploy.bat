@echo off
setlocal enabledelayedexpansion

for /f "usebackq tokens=1,* delims==" %%a in ("%~dp0.env") do set "%%a=%%b"

set SRC=%~dp0scripts
set DST=%GAME_DIR%\%MOD_REL%\scripts

echo Deploying scripts to %DST%...
robocopy "%SRC%" "%DST%" /MIR /NJH /NJS /NP /NDL

if %errorlevel% leq 7 (
    echo Deploy OK
) else (
    echo Deploy FAILED (errorlevel=%errorlevel%)
    exit /b %errorlevel%
)
