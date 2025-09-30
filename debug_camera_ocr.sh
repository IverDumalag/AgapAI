#!/bin/bash

# Debug Script for Camera OCR Issues
# Run this after making changes to test the camera functionality

echo "🔍 Camera OCR Debug Test Script"
echo "================================"

echo "1️⃣ Cleaning and rebuilding project..."
flutter clean
flutter pub get

echo "2️⃣ Building debug APK..."
flutter build apk --debug

echo "3️⃣ Installing and running app..."
flutter run --debug

echo "🧪 Manual Testing Checklist:"
echo "============================="
echo "[ ] Camera preview loads without errors"
echo "[ ] Camera permissions are granted"
echo "[ ] Image capture works (tap Scan button)"
echo "[ ] Navigation to OCR screen happens immediately after capture"
echo "[ ] OCR processing starts (loading indicator should show)"
echo "[ ] OCR completes successfully with text results"
echo "[ ] No 'Surface was abandoned' errors in logs"
echo "[ ] No camera device errors (code 4 or 5)"
echo "[ ] Back navigation works properly"
echo "[ ] Camera resumes correctly after returning"

echo ""
echo "📱 Monitor these logs for issues:"
echo "================================"
echo "flutter logs | grep -E '(Camera|OCR|Surface|ScanResult)'"
echo ""
echo "🔍 Look for these specific messages:"
echo "- 'Starting navigation to result screen'"
echo "- 'File exists: true'"
echo "- 'Navigating to ScanResultScreen...'"
echo "- '[ScanResultViewModel] Constructor called'"
echo "- '[ScanResultViewModel] Starting OCR processing...'"
echo "- '[ScanResultViewModel] OCR completed'"
echo ""
echo "❌ Watch out for these error patterns:"
echo "- 'Surface was abandoned'"
echo "- 'Unable to configure camera'"
echo "- 'CameraDevice error received'"
echo "- 'StateError{code=4'"
echo ""
echo "🎯 If still seeing issues, check:"
echo "1. Camera permissions in Android settings"
echo "2. Device has sufficient storage space"
echo "3. Try on different Android device/emulator"
echo "4. Check if image file is actually created and readable"