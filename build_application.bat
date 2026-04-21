@echo off
cd /d "%~dp0"
echo Starting Clean Flutter Build & Icon Update from: %CD%
echo Please wait, this may take a few minutes...

set JAVA_HOME=C:\Program Files\Android\Android Studio\jbr

echo 1. Cleaning old application files...
call "C:\Users\pc\Desktop\tst1\New folder\flutter\bin\flutter.bat" clean > nul

echo 2. Setting up new Application Icon...
if not exist "assets" mkdir assets
copy /Y "C:\Users\pc\.gemini\antigravity\brain\25432f31-8db1-4054-8c5e-446daddd759c\app_icon_1776260080100.png" "assets\app_icon.png" > nul
call "C:\Users\pc\Desktop\tst1\New folder\flutter\bin\flutter.bat" pub get
call "C:\Users\pc\Desktop\tst1\New folder\flutter\bin\flutter.bat" pub run flutter_launcher_icons

echo 3. Building the final APK...
call "C:\Users\pc\Desktop\tst1\New folder\flutter\bin\flutter.bat" build apk

echo ========================================================
echo Build Complete! Press any key to close this and open the folder.
if errorlevel 1 (
   echo ERROR DETECTED! PLEASE SCREENSHOT THIS WINDOW IF NO APK IS FOUND.
)
echo ========================================================
pause
explorer "build\app\outputs\flutter-apk\release"
explorer "build\app\outputs\flutter-apk"
