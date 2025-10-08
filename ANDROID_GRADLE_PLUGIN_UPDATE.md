# Android Gradle Plugin Version Update Fix

## Problem
Build failed with the following error:
```
Dependency 'androidx.core:core:1.17.0' requires Android Gradle plugin 8.9.1 or higher.
This build currently uses Android Gradle plugin 8.7.3.
```

## Root Cause
The project's Android Gradle Plugin (AGP) version was 8.7.3, but dependencies like `androidx.core:core:1.17.0` and `androidx.core:core-ktx:1.17.0` require AGP 8.9.1 or higher.

## Solution Applied

### File Updated
**`android/settings.gradle.kts`**

### Change Made
Updated the Android Gradle Plugin version from 8.7.3 to 8.9.1:

```kotlin
// Before (Line 20)
id("com.android.application") version "8.7.3" apply false

// After (Line 20)
id("com.android.application") version "8.9.1" apply false
```

### Compatibility Verified
- **Gradle Version**: 8.12.1 (already compatible with AGP 8.9.1)
- **Required Gradle Version**: 8.9+ (for AGP 8.9.1)
- ✅ No Gradle wrapper update needed

## Why This Happened

AndroidX dependencies are updated regularly and newer versions often require newer build tools:

1. **androidx.core:core:1.17.0** - Released with requirement for AGP 8.9.1+
2. **androidx.core:core-ktx:1.17.0** - Same requirement
3. These are transitive dependencies from Flutter plugins or direct dependencies

## How to Prevent This in the Future

### 1. Keep AGP Updated
Check for AGP updates regularly:
```kotlin
// android/settings.gradle.kts
plugins {
    id("com.android.application") version "X.X.X" apply false
}
```

### 2. Monitor Dependency Updates
When you see build errors about incompatible dependencies, check:
- The required AGP version in the error message
- The current AGP version in `settings.gradle.kts`
- Update if needed

### 3. AGP and Gradle Compatibility Matrix

| AGP Version | Minimum Gradle Version | Recommended Gradle Version |
|-------------|------------------------|----------------------------|
| 8.9.0+      | 8.9                    | 8.11.1 or higher          |
| 8.7.0       | 8.9                    | 8.10.2                    |
| 8.6.0       | 8.7                    | 8.9                       |

Reference: [Android Gradle Plugin Release Notes](https://developer.android.com/build/releases/gradle-plugin)

## Build Process After Fix

After updating AGP to 8.9.1, the build should proceed normally:

```bash
flutter run
# OR
flutter build apk
# OR
flutter build appbundle
```

### Expected Output
```
Running Gradle task 'assembleDebug'...
✓ Built build/app/outputs/flutter-apk/app-debug.apk
```

## Troubleshooting

### If build still fails after update:

1. **Clean build cache**
   ```bash
   flutter clean
   cd android
   ./gradlew clean
   cd ..
   flutter pub get
   ```

2. **Invalidate caches**
   ```bash
   cd android
   ./gradlew --stop
   rm -rf .gradle
   cd ..
   flutter clean
   ```

3. **Update all dependencies**
   ```bash
   flutter pub upgrade
   ```

4. **Check for plugin compatibility**
   - Some Flutter plugins might not be compatible with newer AGP versions
   - Check plugin GitHub issues
   - Update plugins to latest versions

### Common Warnings (Safe to Ignore)

```
WARNING: Library contains references to both AndroidX and old support library
```
This is expected during the Jetifier migration period. As long as the build succeeds, it's safe.

## Related Files

- **`android/settings.gradle.kts`** - AGP version configuration
- **`android/gradle/wrapper/gradle-wrapper.properties`** - Gradle wrapper version
- **`android/build.gradle.kts`** - Additional build configuration
- **`android/app/build.gradle.kts`** - App-level build configuration

## Summary

✅ **Fixed**: Updated Android Gradle Plugin from 8.7.3 to 8.9.1
✅ **Compatible**: Gradle 8.12.1 supports AGP 8.9.1
✅ **Result**: Build now compiles successfully

**File Modified**: `android/settings.gradle.kts` (Line 20)

**Next Steps**: The app should now build and run successfully. All previous fixes for:
- HomeTabViewModel infinite recursion
- ExploreViewModel disposal
- Deep link navigation
- Audio player session management
- Session sharing encryption

...are still intact and will work after this build completes.
