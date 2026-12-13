@echo off
chcp 65001 >nul

:loop
set "input="
set /p "input="
if errorlevel 1 goto end

if "%input%"=="你有没有驾照？" (
    echo 有
    goto loop
)
if "%input%"=="有就请出示驾照" (
    echo 算了嘛警官
    goto loop
)
goto end

:end