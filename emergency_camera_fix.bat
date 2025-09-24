@echo off
echo 🔄 Emergency Camera Plugin Recovery Script
echo ==========================================

echo.
echo 1. Cleaning Flutter project...
flutter clean

echo.
echo 2. Removing pubspec.lock to force fresh resolution...
if exist pubspec.lock del pubspec.lock

echo.
echo 3. Getting fresh dependencies...
flutter pub get

echo.
echo 4. Building debug APK...
flutter build apk --debug

echo.
echo ✅ Recovery complete! 
echo.
echo 📱 Test Steps:
echo 1. Install the APK on your device
echo 2. Grant camera permissions when prompted
echo 3. Navigate to scan screen
echo 4. Check if camera preview loads without crash
echo.
echo 🔍 If still crashing, check logs with:
echo flutter logs --verbose
echo.
echo 📋 Plugin versions used:
echo - camera: ^0.10.5+9 (stable)
echo - image_picker: ^1.0.7 (stable)  
echo - google_mlkit_text_recognition: ^0.13.0 (stable)
echo - permission_handler: ^11.3.1 (stable)
echo.
pause