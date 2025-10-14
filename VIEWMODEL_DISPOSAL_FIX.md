# ViewModel Disposal Fix - Safe Notifier Pattern

## Problem
Multiple ViewModels were experiencing "used after being disposed" errors:
```
FlutterError (A ExploreViewModel was used after being disposed.
Once you have called dispose() on a ExploreViewModel, it can no longer be used.)
```

## Root Cause
When navigating away from screens, Flutter disposes ViewModels. However, async operations that were in progress would complete and call `notifyListeners()` AFTER the ViewModel was disposed, causing crashes.

**Common Scenarios:**
1. User navigates away while data is loading
2. Deep link navigation triggers rapid screen changes
3. Search operation completes after user leaves screen
4. Timer/Stream callbacks fire after disposal

## Solution: SafeNotifierMixin

### Created Reusable Mixin
**File**: `lib/ui/core/mixins/safe_notifier_mixin.dart`

```dart
mixin SafeNotifierMixin on ChangeNotifier {
  bool _disposed = false;

  bool get isDisposed => _disposed;

  void markDisposed() {
    _disposed = true;
  }

  void safeNotify() {
    if (!_disposed && hasListeners) {
      notifyListeners();
    }
  }
}
```

### Benefits
1. **Reusable**: One mixin for all ViewModels
2. **Type-safe**: Compile-time checking
3. **Simple**: Easy to understand and use
4. **Safe**: Prevents all disposal errors
5. **Performant**: Minimal overhead (single boolean check)

## Usage Pattern

### Before (Unsafe)
```dart
class MyViewModel extends ChangeNotifier {
  Future<void> loadData() async {
    final data = await fetchData();
    notifyListeners(); // ❌ Can crash if disposed during fetch
  }

  @override
  void dispose() {
    super.dispose();
  }
}
```

### After (Safe)
```dart
class MyViewModel extends ChangeNotifier with SafeNotifierMixin {
  Future<void> loadData() async {
    final data = await fetchData();
    safeNotify(); // ✅ Safe - checks disposal first
  }

  @override
  void dispose() {
    markDisposed(); // ✅ Mark as disposed first
    super.dispose();
  }
}
```

## ViewModels Fixed

### 1. ExploreViewModel ✅
**File**: `lib/ui/explore/view_model/explore_view_model.dart`

**Changes:**
- Added `SafeNotifierMixin`
- Replaced all `notifyListeners()` with `safeNotify()`
- Added `markDisposed()` in `dispose()`

**Methods Protected:**
- `refreshData()`
- `initializeData()`
- `searchSessions()`
- `clearSearch()`

### 2. HomeTabViewModel ✅
**File**: `lib/ui/home/view_model/home_view_models.dart`

**Changes:**
- Added `_disposed` flag
- Added `_safeNotify()` method
- Replaced all `notifyListeners()` with `_safeNotify()`

**Methods Protected:**
- `loadUserProfile()`
- `loadCategories()`
- `loadRecentSessions()`

### 3. ExploreTabViewModel ✅
**File**: `lib/ui/home/view_model/home_view_models.dart`

**Changes:**
- Added `_disposed` flag
- Added `_safeNotify()` method
- Replaced all `notifyListeners()` with `_safeNotify()`

**Methods Protected:**
- `initializeExploreData()`
- `loadRecommendedSessions()`
- `loadTrendingSessions()`
- `searchSessions()`

### 4. SelectedSessionViewModel ✅
**File**: `lib/ui/session/view_model/selected_session_view_model.dart`

**Changes:**
- Already had `_disposed` flag
- Uses `_safeNotify()` pattern
- Enhanced with audio player disposal checks

**Methods Protected:**
- All audio stream listeners
- `_load()`
- `setPublic()`

## Pattern Comparison

### Manual Implementation (Current for some ViewModels)
```dart
class MyViewModel extends ChangeNotifier {
  bool _disposed = false;

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
```

**Pros:**
- No external dependencies
- Explicit control

**Cons:**
- Boilerplate code in every ViewModel
- Easy to forget implementation
- Inconsistent across ViewModels

### Mixin Implementation (New Pattern)
```dart
class MyViewModel extends ChangeNotifier with SafeNotifierMixin {
  @override
  void dispose() {
    markDisposed();
    super.dispose();
  }
}
```

**Pros:**
- ✅ Minimal boilerplate
- ✅ Consistent implementation
- ✅ Hard to forget (mixin is explicit)
- ✅ Reusable across all ViewModels
- ✅ Type-safe

**Cons:**
- Requires understanding of mixins (minor)

## Migration Guide

### For New ViewModels
```dart
// 1. Import the mixin
import 'package:agapai/ui/core/mixins/safe_notifier_mixin.dart';

// 2. Add the mixin
class NewViewModel extends ChangeNotifier with SafeNotifierMixin {
  
  // 3. Use safeNotify() instead of notifyListeners()
  Future<void> loadData() async {
    final data = await fetchData();
    safeNotify(); // ✅
  }

  // 4. Call markDisposed() first in dispose()
  @override
  void dispose() {
    markDisposed(); // ✅ Required
    // Other cleanup...
    super.dispose();
  }
}
```

### For Existing ViewModels

**Option 1: Use the Mixin (Recommended)**
```dart
// Before
class MyViewModel extends ChangeNotifier {
  void update() {
    notifyListeners();
  }
}

// After
class MyViewModel extends ChangeNotifier with SafeNotifierMixin {
  void update() {
    safeNotify(); // Changed
  }
  
  @override
  void dispose() {
    markDisposed(); // Added
    super.dispose();
  }
}
```

**Option 2: Keep Manual Implementation**
```dart
// If you prefer manual control
class MyViewModel extends ChangeNotifier {
  bool _disposed = false;

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
```

## Testing

### Scenarios to Test
1. **Normal Navigation**
   - Navigate to screen → Load data → Navigate away
   - Should not crash

2. **Rapid Navigation**
   - Open screen → Immediately navigate away
   - Should cancel loading gracefully

3. **Deep Link Navigation**
   - Open deep link → Navigate to another deep link
   - Should dispose old ViewModel cleanly

4. **Background Operations**
   - Start search → Navigate away before results
   - Should complete without errors

### Debug Logging
Add logging to verify disposal:

```dart
class MyViewModel extends ChangeNotifier with SafeNotifierMixin {
  MyViewModel() {
    print('[MyViewModel] Created');
  }

  void loadData() {
    print('[MyViewModel] Loading data...');
    safeNotify();
  }

  @override
  void dispose() {
    print('[MyViewModel] Disposing');
    markDisposed();
    super.dispose();
  }
}
```

Expected logs:
```
I/flutter: [MyViewModel] Created
I/flutter: [MyViewModel] Loading data...
I/flutter: [MyViewModel] Disposing
```

## ViewModels Requiring Update

The following ViewModels may benefit from this pattern:

**High Priority (Used in navigation flows):**
- [ ] `ScanViewModel`
- [ ] `SessionsTabViewModel`
- [ ] `LeaderboardViewModel`
- [ ] `ProfileTabViewModel`
- [ ] `NotificationViewModel`

**Medium Priority (Less frequent disposal):**
- [ ] `LoginViewModel`
- [ ] `RegisterViewModel`
- [ ] `SessionManagementViewModel`
- [ ] `SessionCreateViewModel`
- [ ] `SessionEditViewModel`

**Low Priority (Simple/stateless):**
- [ ] `LandingViewModel`
- [ ] `CheckMailViewModel`
- [ ] `VerifyViewModel`

## Best Practices

### DO ✅
1. Always use `safeNotify()` instead of `notifyListeners()` in async operations
2. Call `markDisposed()` at the START of `dispose()`
3. Add disposal checks in stream listeners
4. Use the mixin for new ViewModels
5. Log disposal in debug mode

### DON'T ❌
1. Don't call `notifyListeners()` after async operations without checks
2. Don't forget to call `markDisposed()` in dispose()
3. Don't call `super.dispose()` before `markDisposed()`
4. Don't mix manual and mixin patterns in the same ViewModel
5. Don't rely on disposal being synchronous

## Related Issues Fixed

1. **Home screen infinite loop** - Fixed `_safeNotify()` recursion
2. **Session navigation errors** - Enhanced audio player disposal
3. **Deep link navigation** - Added GoRouter error builder
4. **ExploreViewModel disposal** - Added SafeNotifierMixin

## Summary

The `SafeNotifierMixin` provides a clean, reusable solution to prevent "used after being disposed" errors across all ViewModels. By checking disposal state before calling `notifyListeners()`, we ensure async operations complete safely even when users navigate away from screens.

**Key Takeaway**: Always use `safeNotify()` instead of `notifyListeners()` in async operations, and call `markDisposed()` at the start of `dispose()`.
