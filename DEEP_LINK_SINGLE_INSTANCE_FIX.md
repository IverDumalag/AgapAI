# Deep Link Single Instance Fix

## Problem
When clicking a deep link (e.g., `agapai://session/dFY`), the app was opening a new instance instead of:
- Bringing the existing app to the foreground if already running
- Navigating to the session within the existing instance

## Root Cause
1. **Launch Mode**: The app was using `singleTop` launch mode, which creates a new instance if the app is not at the top of the task stack
2. **Navigation Timing**: Navigation was happening too quickly before the app context was fully ready
3. **Missing Post-Frame Callback**: Navigation wasn't waiting for the current frame to complete

## Solution

### 1. Updated AndroidManifest.xml
Changed `android:launchMode` from `singleTop` to `singleTask`:

```xml
<activity
    android:name=".MainActivity"
    android:exported="true"
    android:launchMode="singleTask"  <!-- Changed from singleTop -->
    android:taskAffinity=""
    ...>
```

**Why `singleTask`?**
- Ensures only ONE instance of the app exists
- When a deep link is clicked and the app is already running, Android brings the existing instance to the foreground
- The existing MainActivity receives the new intent via `onNewIntent()`
- The app_links package handles this automatically

### 2. Updated DeepLinkHandler Navigation
Added `WidgetsBinding.instance.addPostFrameCallback()` to ensure navigation happens after the current frame:

```dart
// Use a post-frame callback to ensure navigation happens after current frame
if (context.mounted) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (context.mounted) {
      try {
        context.go(route);
        debugPrint('[DeepLinkHandler] Navigation successful');
      } catch (e) {
        debugPrint('[DeepLinkHandler] Navigation error: $e');
      }
    }
  });
}
```

### 3. Increased Initial Link Delay
Changed the delay from 500ms to 800ms to ensure the app is fully initialized:

```dart
await Future.delayed(const Duration(milliseconds: 800));
```

## How It Works Now

### Scenario 1: App is Closed (Cold Start)
1. User clicks deep link: `agapai://session/dFY`
2. Android launches the app with `singleTask` mode
3. App initializes and shows splash screen
4. DeepLinkHandler waits 800ms for app to be ready
5. Decrypts session ID: `dFY` → `51`
6. Navigates to `/session/51`

### Scenario 2: App is Running in Background (Warm Start)
1. User clicks deep link: `agapai://session/dFY`
2. Android brings the EXISTING app instance to foreground
3. MainActivity receives the new intent via `onNewIntent()`
4. app_links package emits the URI to `uriLinkStream`
5. DeepLinkHandler receives the URI immediately
6. Uses post-frame callback to wait for current frame
7. Decrypts session ID and navigates to session
8. **No new app instance created!**

### Scenario 3: App is Already in Foreground
1. User clicks deep link while app is visible
2. Same as Scenario 2, but no need to bring to foreground
3. Navigation happens within the same instance

## Testing Checklist

- [ ] **Test 1**: App closed → Click deep link → App opens to correct session
- [ ] **Test 2**: App in background → Click deep link → App comes to foreground and navigates to session
- [ ] **Test 3**: App in foreground → Click deep link → App navigates to session (no new instance)
- [ ] **Test 4**: Click deep link → Go back → App should return to previous screen (not exit)
- [ ] **Test 5**: Click multiple deep links rapidly → Should navigate correctly without crashes
- [ ] **Test 6**: App has multiple screens open → Click deep link → Should navigate from any screen

## Key Files Modified

1. **android/app/src/main/AndroidManifest.xml**
   - Changed `launchMode` from `singleTop` to `singleTask`

2. **lib/services/deep_link_handler.dart**
   - Added `WidgetsBinding.instance.addPostFrameCallback()` for navigation
   - Increased initial link delay to 800ms
   - Simplified navigation error handling

## Android Launch Modes Comparison

| Launch Mode | Behavior | Use Case |
|-------------|----------|----------|
| `standard` | Creates new instance every time | Default, not suitable for deep links |
| `singleTop` | Reuses instance if at top of stack | Good for notifications, but not deep links |
| `singleTask` | Only one instance in the system | **Perfect for deep links** |
| `singleInstance` | Only one instance + separate task | Too restrictive for most apps |

## Deep Link Flow Diagram

```
User Clicks Link (agapai://session/dFY)
    ↓
Android Intent System
    ↓
Is app already running? ──NO──→ Launch new app instance
    │                             ↓
    YES                         Wait 800ms for initialization
    │                             ↓
    ↓                           Decrypt ID (dFY → 51)
Bring existing instance         ↓
to foreground                   Navigate to /session/51
    ↓
Send intent to MainActivity.onNewIntent()
    ↓
app_links emits URI to uriLinkStream
    ↓
DeepLinkHandler receives URI
    ↓
Post-frame callback waits for current frame
    ↓
Decrypt ID (dFY → 51)
    ↓
Navigate to /session/51 in SAME instance
```

## Related Documentation

- [SHARE_LINK_ENCRYPTION_COMPLETE.md](./SHARE_LINK_ENCRYPTION_COMPLETE.md) - Session ID encryption system
- [DEEP_LINK_NAVIGATION_FIX.md](./DEEP_LINK_NAVIGATION_FIX.md) - GoRouter error handling for deep links
- [Android Launch Modes](https://developer.android.com/guide/components/activities/tasks-and-back-stack#TaskLaunchModes)
- [app_links Package](https://pub.dev/packages/app_links)

## Troubleshooting

### Issue: Deep link still opens new instance
**Solution**: Make sure you've rebuilt the app after changing AndroidManifest.xml
```bash
flutter clean
flutter run
```

### Issue: Navigation doesn't happen
**Check**:
1. Is the router initialized? (Check main.dart)
2. Is DeepLinkHandler initialized after first frame?
3. Check debug logs for decryption errors

### Issue: App crashes when clicking deep link
**Check**:
1. Is the session ID valid?
2. Does the user have access to the session?
3. Check authentication state in router redirect

---

**Last Updated**: October 8, 2025  
**Related Issue**: Deep links opening new app instances instead of navigating in existing instance
