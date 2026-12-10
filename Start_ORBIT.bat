@echo off
setlocal EnableExtensions
cd /d "%~dp0"
title ORBIT-AI
set "PORT=8787"
set "URL=http://127.0.0.1:%PORT%"
set "PY="

REM ---- find a working Python 3 ----
py -3 -c "import sys" >nul 2>&1
if not errorlevel 1 set "PY=py -3"
if defined PY goto havepy
python -c "import sys; sys.exit(0 if sys.version_info[0]==3 else 1)" >nul 2>&1
if not errorlevel 1 set "PY=python"
if defined PY goto havepy
set "MSG=Python 3 was not found. Install it from https://www.python.org/downloads/ and tick 'Add python.exe to PATH' in the installer, then run this file again."
goto fail

:havepy
REM ---- already running? just open it ----
curl -fsS "%URL%/health" >nul 2>&1
if not errorlevel 1 goto already

netstat -ano | findstr /r /c:":%PORT% .*LISTENING" >nul 2>&1
if not errorlevel 1 (
  set "MSG=Port %PORT% is already used by another program. Close it and try again."
  goto fail
)

echo Checking Python environment...
if not exist ".venv\Scripts\python.exe" (
  %PY% -m venv .venv
  if errorlevel 1 (
    set "MSG=Could not create the Python environment."
    goto fail
  )
)

echo Installing/checking chatbot dependencies (first launch may take a minute)...
".venv\Scripts\python.exe" -m pip install --disable-pip-version-check -q --upgrade pip
".venv\Scripts\python.exe" -m pip install --disable-pip-version-check -q -r requirements.txt
if errorlevel 1 (
  set "MSG=Could not install requirements. Check your internet connection."
  goto fail
)

REM ---- ask for the Gemini key once; saved only in this folder's .env ----
set "HASKEY="
if exist ".env" findstr /r /c:"^GEMINI_API_KEY=." ".env" >nul 2>&1 && set "HASKEY=1"
if defined HASKEY goto startsrv
echo.
echo Enter your Gemini API key (it is hidden while you type, then press Enter).
powershell -NoProfile -ExecutionPolicy Bypass -Command "$s=Read-Host 'Gemini API key' -AsSecureString; $k=[Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($s)).Trim(); if($k){Set-Content -Path '.env' -Value ('GEMINI_API_KEY='+$k) -Encoding ASCII}"
findstr /r /c:"^GEMINI_API_KEY=." ".env" >nul 2>&1
if errorlevel 1 (
  set "MSG=No API key was entered."
  goto fail
)

:startsrv
echo Starting ORBIT-AI at %URL% ...
echo Keep this window open while chatting. Close it (or press Ctrl+C) to stop.
start "" /min powershell -NoProfile -WindowStyle Hidden -Command "for($i=0;$i -lt 40;$i++){try{Invoke-WebRequest -UseBasicParsing '%URL%/health' -TimeoutSec 1 | Out-Null; Start-Process '%URL%'; break}catch{Start-Sleep -Seconds 1}}"
".venv\Scripts\python.exe" -m uvicorn server:app --host 127.0.0.1 --port %PORT% --log-level info
set "MSG=The chatbot server stopped. Read any error shown above."
goto fail

:already
echo ORBIT-AI is already running. Opening the chat...
start "" "%URL%"
exit /b 0

:fail
echo.
echo ORBIT-AI could not start: %MSG%
echo.
pause
exit /b 1
