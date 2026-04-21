@echo off
setlocal
:: مسار فلاتر الخاص بجهازك
set FLUTTER_PATH=C:\Users\pc\Desktop\tst1\flutter\bin\flutter.bat

echo ==========================================
echo       Product Studio - Final Build
echo ==========================================
echo.

echo [1/2] Preparing dependencies...
call "%FLUTTER_PATH%" pub get

echo.
echo [2/2] Building APK (Please wait)...
:: نستخدم امر البناء المباشر بدون اي اضافات معقدة
call "%FLUTTER_PATH%" build apk --debug

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ==========================================
    echo    SUCCESS! APK generated.
    echo ==========================================
    echo.
    echo Opening folder: build\app\outputs\flutter-apk\
    explorer build\app\outputs\flutter-apk\
) else (
    echo.
    echo [!] Build Failed. Trying one last way...
    call "%FLUTTER_PATH%" build apk --release --no-shrink
)

echo.
pause
