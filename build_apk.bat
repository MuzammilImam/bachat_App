@echo off
setlocal
echo ========================================================
echo   Bachat App - 1-Click APK Builder (Ali Team Lead)
echo ========================================================
echo.
set "FLUTTER_SDK=C:\Users\Hp\AppData\Local\FlutterSDK\flutter_windows_3.16.2-stable\flutter"
set "PATH=%SystemRoot%\system32;%SystemRoot%;%SystemRoot%\System32\WindowsPowerShell\v1.0\;G:\Git\cmd;G:\Git\bin;C:\Program Files\Java\jdk-18.0.1.1\bin;%FLUTTER_SDK%\bin;%PATH%"

cd /d "%~dp0"

echo [1/2] Building Release APK...
call "%FLUTTER_SDK%\bin\flutter.bat" build apk --release

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo [!] Release build had an issue, building Debug APK instead...
    call "%FLUTTER_SDK%\bin\flutter.bat" build apk --debug
)

echo.
echo ========================================================
echo   Build Complete! Generated APKs:
echo ========================================================
dir /b "%~dp0build\app\outputs\flutter-apk\*.apk"
echo.
echo File locations:
echo Release APK: %~dp0build\app\outputs\flutter-apk\app-release.apk
echo Debug APK:   %~dp0build\app\outputs\flutter-apk\app-debug.apk
echo ========================================================
pause
