@echo off
:: ======================================================
:: AUTO-ELEVATE TO ADMIN
:: ======================================================
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting administrator access...
    powershell -Command "Start-Process '%~f0' -Verb runAs"
    exit /b
)

echo ----------------------------------------
echo   VaultCS Installer (Admin Mode)
echo ----------------------------------------

:: ======================================================
:: CHECK PYTHON INSTALLED
:: ======================================================
echo Checking for Python installation...

where python >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo ❌ ERROR: Python is NOT installed.
    echo Please install Python 3.9+ from:
    echo https://www.python.org/downloads/windows/
    echo.
    pause
    exit /b
)

echo ✔ Python detected!
echo.


:: ======================================================
:: CHECK IF SELENIUM IS INSTALLED
:: ======================================================
echo Checking for Selenium package...

python -c "import selenium" >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Selenium is NOT installed.
    echo Installing Selenium using pip...

    python -m pip install selenium
    if %errorlevel% neq 0 (
        echo ❌ Selenium installation failed!
        pause
        exit /b
    )
    echo ✔ Selenium installed successfully!
) else (
    echo ✔ Selenium already installed!
)

echo.


:: ======================================================
:: INSTALLATION DIRECTORY
:: ======================================================
set TARGET=C:\Program Files
echo Creating installation directory: %TARGET%
mkdir "%TARGET%" >nul 2>&1


:: ======================================================
:: COPY FILES
:: ======================================================
echo Copying VaultCS program files...

copy /Y "%~dp0vaultcs_launcher.bat" "%TARGET%"
copy /Y "%~dp0vaultcs_selenium_runner.py" "%TARGET%"
copy /Y "%~dp0app.json" "%TARGET%"

echo ✔ Files copied successfully!
echo.


:: ======================================================
:: ADD REGISTRY KEYS
:: ======================================================
echo Adding registry keys...

reg add "HKCU\Software\Google\Chrome\NativeMessagingHosts\app" ^
 /ve /t REG_SZ /d "%TARGET%\app.json" /f

reg add "HKLM\Software\Google\Chrome\NativeMessagingHosts\app" ^
 /ve /t REG_SZ /d "%TARGET%\app.json" /f

echo ✔ Registry entries created!
echo.


:: ======================================================
:: INSTALL COMPLETE
:: ======================================================
echo ----------------------------------------
echo   ✔ VaultCS Installed Successfully!
echo ----------------------------------------
pause
