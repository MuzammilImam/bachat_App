@echo off
setlocal
echo ========================================================
echo   Bachat App - 1-Click Compact APK Builder (Ali Lead)
echo ========================================================
echo.
set "FLUTTER_SDK=C:\Users\Hp\AppData\Local\FlutterSDK\flutter_windows_3.16.2-stable\flutter"
set "PATH=%SystemRoot%\system32;%SystemRoot%;%SystemRoot%\System32\WindowsPowerShell\v1.0\;G:\Git\cmd;G:\Git\bin;C:\Program Files\Java\jdk-18.0.1.1\bin;%FLUTTER_SDK%\bin;%PATH%"

cd /d "%~dp0"

echo Cleaning stale APK outputs so timestamps are always fresh...
del /f /q "%~dp0build\app\outputs\flutter-apk\*.apk" 2>nul
del /f /q "%~dp0build\app\outputs\flutter-apk\*.sha1" 2>nul

echo.
echo [1/2] Building Compact Split-ABI Release APKs (arm64-v8a / armeabi-v7a)...
call "%FLUTTER_SDK%\bin\flutter.bat" build apk --split-per-abi --release
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Release APK build failed with code %ERRORLEVEL%!
    if /i not "%~1"=="--nopause" pause
    exit /b %ERRORLEVEL%
)

echo.
echo [2/2] Building Debug APK...
call "%FLUTTER_SDK%\bin\flutter.bat" build apk --debug
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Debug APK build failed with code %ERRORLEVEL%!
    if /i not "%~1"=="--nopause" pause
    exit /b %ERRORLEVEL%
)

echo.
echo ========================================================
echo   Build Complete! Generated APKs:
echo ========================================================
dir "%~dp0build\app\outputs\flutter-apk\*.apk"
echo.
echo Recommended Phone Release APK: %~dp0build\app\outputs\flutter-apk\app-arm64-v8a-release.apk
echo Legacy Phone Release APK:      %~dp0build\app\outputs\flutter-apk\app-armeabi-v7a-release.apk
echo Debug APK:                     %~dp0build\app\outputs\flutter-apk\app-debug.apk
echo ========================================================
if /i not "%~1"=="--nopause" pause
