@echo off
python -m venv .venv
if errorlevel 1 exit /b %errorlevel%

.venv\Scripts\python.exe -m pip install -r requirements.txt
if errorlevel 1 exit /b %errorlevel%

set PYTHONPATH=src
.venv\Scripts\python.exe -m hello.main
exit /b %errorlevel%
