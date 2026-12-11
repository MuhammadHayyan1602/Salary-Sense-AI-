@echo off
title SalarySense AI
cd /d "%~dp0"
echo ============================================
echo   SalarySense AI - starting
echo ============================================

if exist venv\Scripts\python.exe goto have_venv
echo [1/3] Creating virtual environment...
python -m venv venv
if errorlevel 1 goto nopython

:have_venv
echo [2/3] Installing packages - first time takes 1 to 3 minutes...
venv\Scripts\python.exe -m pip install -q -r requirements.txt
if errorlevel 1 goto pipfail

if exist models\salary_model.joblib goto have_model
echo [3/3] Training the model - about 1 minute...
venv\Scripts\python.exe train.py
if errorlevel 1 goto trainfail

:have_model
echo.
echo Dashboard: http://localhost:8000   Press Ctrl+C to stop.
start "" cmd /c "timeout /t 4 >nul & start http://localhost:8000"
venv\Scripts\python.exe -m uvicorn app.main:app
goto end

:nopython
echo.
echo ERROR: Python was not found. Install Python 3.10 or newer from python.org
echo and tick "Add Python to PATH", then run this file again.
goto end

:pipfail
echo.
echo ERROR: package installation failed. Check your internet and run again.
goto end

:trainfail
echo.
echo ERROR: training failed. Copy the error above and send it for help.

:end
echo.
pause
