@echo off
python -m venv .venv
if errorlevel 1 exit /b %errorlevel%

.venv\Scripts\python.exe -m pip install -r requirements.txt
if errorlevel 1 exit /b %errorlevel%

.venv\Scripts\python.exe -m pytest -q
if errorlevel 1 exit /b %errorlevel%

.venv\Scripts\python.exe -m PyInstaller --onefile --name hello --distpath dist src\hello\main.py
if errorlevel 1 exit /b %errorlevel%

for /f "delims=" %%i in ('dist\hello.exe') do set "OUTPUT=%%i"
if errorlevel 1 exit /b %errorlevel%
if not "%OUTPUT%"=="Hello, World!" exit /b 1
