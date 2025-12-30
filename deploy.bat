@echo off
REM Deployment script for Flask application on Windows
REM This script simulates the deployment process

echo ========================================
echo Flask Application Deployment Script
echo ========================================
echo.

REM Set deployment directory
set DEPLOY_DIR=C:\deployment\flask-app
set BACKUP_DIR=C:\deployment\backup
set TIMESTAMP=%date:~-4,4%%date:~-10,2%%date:~-7,2%_%time:~0,2%%time:~3,2%%time:~6,2%
set TIMESTAMP=%TIMESTAMP: =0%

echo Deployment Directory: %DEPLOY_DIR%
echo Timestamp: %TIMESTAMP%
echo.

REM Create deployment directory if it doesn't exist
if not exist "%DEPLOY_DIR%" (
    echo Creating deployment directory...
    mkdir "%DEPLOY_DIR%"
    echo Deployment directory created.
) else (
    echo Deployment directory exists.
    
    REM Backup existing deployment
    if exist "%DEPLOY_DIR%\app.py" (
        echo Creating backup of existing deployment...
        if not exist "%BACKUP_DIR%" mkdir "%BACKUP_DIR%"
        xcopy /E /Y /I "%DEPLOY_DIR%" "%BACKUP_DIR%\backup_%TIMESTAMP%"
        echo Backup created at: %BACKUP_DIR%\backup_%TIMESTAMP%
    )
)
echo.

REM Copy application files
echo Copying application files...
if exist "build\" (
    xcopy /E /Y /I build\* "%DEPLOY_DIR%"
    echo Application files copied from build directory.
) else (
    REM If build directory doesn't exist, copy from current directory
    copy /Y app.py "%DEPLOY_DIR%\"
    if exist "templates\" xcopy /E /Y /I templates "%DEPLOY_DIR%\templates\"
    if exist "static\" xcopy /E /Y /I static "%DEPLOY_DIR%\static\"
    copy /Y requirements.txt "%DEPLOY_DIR%\"
    echo Application files copied from source directory.
)
echo.

REM Create/Update deployment info file
echo Creating deployment information file...
(
    echo Deployment Information
    echo ======================
    echo Deployment Date: %date%
    echo Deployment Time: %time%
    echo Deployed By: %USERNAME%
    echo Computer: %COMPUTERNAME%
    echo Build Number: %BUILD_NUMBER%
    echo.
) > "%DEPLOY_DIR%\deployment_info.txt"
echo Deployment information saved.
echo.

REM Set up virtual environment in deployment directory
echo Setting up virtual environment in deployment directory...
cd /d "%DEPLOY_DIR%"
if not exist "venv\" (
    python -m venv venv
    call venv\Scripts\activate.bat
    python -m pip install --upgrade pip
    pip install -r requirements.txt
    echo Virtual environment created and dependencies installed.
) else (
    echo Virtual environment already exists.
)
echo.

REM Stop existing Flask application (if running as a service or background process)
echo Checking for running Flask processes...
tasklist /FI "IMAGENAME eq python.exe" 2>NUL | find /I /N "python.exe">NUL
if "%ERRORLEVEL%"=="0" (
    echo Flask application may be running. Consider stopping it before deployment.
    REM Uncomment the following line to automatically kill Python processes
    REM taskkill /F /IM python.exe
) else (
    echo No running Python processes found.
)
echo.

REM Create a simple start script
echo Creating start script...
(
    echo @echo off
    echo echo Starting Flask Application...
    echo cd /d "%DEPLOY_DIR%"
    echo call venv\Scripts\activate.bat
    echo set FLASK_APP=app.py
    echo set FLASK_ENV=production
    echo python app.py
) > "%DEPLOY_DIR%\start_app.bat"
echo Start script created: %DEPLOY_DIR%\start_app.bat
echo.

REM Verify deployment
echo Verifying deployment...
if exist "%DEPLOY_DIR%\app.py" (
    echo [OK] app.py deployed successfully
) else (
    echo [ERROR] app.py not found in deployment directory
)

if exist "%DEPLOY_DIR%\requirements.txt" (
    echo [OK] requirements.txt deployed successfully
) else (
    echo [ERROR] requirements.txt not found in deployment directory
)

if exist "%DEPLOY_DIR%\venv\" (
    echo [OK] Virtual environment exists
) else (
    echo [WARNING] Virtual environment not found
)
echo.

echo ========================================
echo Deployment completed successfully!
echo ========================================
echo.
echo To start the application, run:
echo %DEPLOY_DIR%\start_app.bat
echo.
echo Or navigate to the deployment directory and run:
echo cd %DEPLOY_DIR%
echo call venv\Scripts\activate.bat
echo python app.py
echo.

exit /b 0
