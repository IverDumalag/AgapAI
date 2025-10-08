# Audio Player Session Navigation Fix

## Problem
When navigating between session screens via deep links or normal navigation, the app encountered audio player conflicts:
- Multiple audio players trying to play simultaneously
- Old sessions not being properly cleaned up
- Stream subscriptions not being cancelled before creating new ones
- Race conditions during navigation causing crashes

## Error Symptoms
```
E/MediaCodec: [mId: 2] audio-debug Stats over last 13809ms
I/MediaCodec: [mId: 2] audio-debug setState: FLUSHING
D/AudioTrack: stop(sessionID=62705)
```

These errors indicated that:
1. Audio player was not being properly disposed when navigating away
2. New session was trying to initialize while old session was still active
3. Stream listeners were accumulating across sessions

## Solution Implemented

### 1. Constructor Enhancement
**File**: `lib/ui/session/view_model/selected_session_view_model.dart`

Added `_clearPreviousAudioSession()` method that:
- Clears the global audio provider if switching to a different session
- Prevents audio conflicts between sessions
- Logs session transitions for debugging

```dart
SelectedSessionViewModel(this.sessionId) {
  print('[SelectedSessionViewModel] Creating ViewModel for session: $sessionId');
  // Clear any previous session from global audio provider
  _clearPreviousAudioSession();
  // Defer heavy loading (TTS/audio) until after first frame
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!_disposed) {
      _load();
    }
  });
}
```

### 2. Audio Preparation Improvements
**Enhanced**: `_prepareAudio()` method

**Added:**
- Disposal checks at multiple critical points
- Cancellation of existing subscriptions before creating new ones
- Stopping existing playback before loading new audio
- Disposal guards in all stream listeners
- Comprehensive error handling with logging

**Key improvements:**
```dart
Future<void> _prepareAudio() async {
  if (_disposed) {
    print('[SelectedSessionViewModel] Skipping audio preparation - already disposed');
    return;
  }

  try {
    print('[SelectedSessionViewModel] Preparing audio player');
    
    // Cancel any existing subscriptions first
    await _posSub?.cancel();
    await _durSub?.cancel();
    await _stateSub?.cancel();
    
    // Stop any existing playback
    try {
      await _player.stop();
    } catch (e) {
      print('[SelectedSessionViewModel] Error stopping player: $e');
    }

    // ... setup listeners with disposal checks ...
    
    _durSub = _player.durationStream.listen((d) {
      if (_disposed) return; // Guard against disposed state
      // ... rest of logic
    });

    _posSub = _player.positionStream.listen((pos) {
      if (_disposed) return; // Guard against disposed state
      // ... rest of logic
    });

    _stateSub = _player.playerStateStream.listen((state) {
      if (_disposed) return; // Guard against disposed state
      // ... rest of logic
    });
```

### 3. Improved Disposal Method
**Enhanced**: `dispose()` method

**Added:**
- Set `_disposed = true` at the very beginning
- Try-catch blocks around all cleanup operations
- Proper player stop before dispose
- Conditional clearing of global audio provider
- Comprehensive logging for debugging

```dart
@override
void dispose() {
  print('[SelectedSessionViewModel] Disposing session: $sessionId');
  _disposed = true; // Set this first!
  
  // Cancel update timer
  _updateTimer?.cancel();
  
  // Stop TTS with error handling
  try {
    _tts.stop();
  } catch (e) {
    print('[SelectedSessionViewModel] Error stopping TTS: $e');
  }
  
  // Cancel all audio subscriptions
  _posSub?.cancel();
  _durSub?.cancel();
  _stateSub?.cancel();
  
  // Stop and dispose audio player
  try {
    _player.stop();
    _player.dispose();
  } catch (e) {
    print('[SelectedSessionViewModel] Error disposing player: $e');
  }
  
  // Clear global provider only if this is the current session
  if (_session != null) {
    try {
      final globalProvider = GlobalAudioProvider();
      if (globalProvider.currentSessionId == sessionId) {
        print('[SelectedSessionViewModel] Clearing global audio session');
        globalProvider.clearCurrentSession();
      }
    } catch (e) {
      print('[SelectedSessionViewModel] Error clearing global session: $e');
    }
  }
  
  super.dispose();
}
```

## Testing Steps

### 1. Test Deep Link Navigation
```bash
# While app is running with a session playing:
1. Share a session to get encrypted deep link (e.g., agapai://session/dFY)
2. Open the deep link while audio is playing in current session
3. Verify: Old session stops cleanly, new session loads without errors
4. Check console logs for proper disposal messages
```

Expected logs:
```
I/flutter: [SelectedSessionViewModel] Disposing session: 51
I/flutter: [SelectedSessionViewModel] Clearing global audio session
I/flutter: [SelectedSessionViewModel] Creating ViewModel for session: 52
I/flutter: [SelectedSessionViewModel] Clearing previous session: 51
I/flutter: [SelectedSessionViewModel] Preparing audio player
I/flutter: [SelectedSessionViewModel] Audio prepared successfully
```

### 2. Test Normal Navigation
```bash
1. Navigate to a session from home screen
2. Start playing audio
3. Navigate back to home
4. Navigate to a different session
5. Verify: No audio conflicts, clean transitions
```

### 3. Test Rapid Navigation
```bash
1. Quickly navigate between multiple sessions using deep links
2. Verify: Each session loads cleanly without audio overlap
3. Check: No memory leaks or accumulating subscriptions
```

## Debug Logging Added

All critical operations now include debug logging with `[SelectedSessionViewModel]` prefix:

- **Constructor**: Session creation and previous session clearing
- **Audio Preparation**: Loading status and disposal checks
- **Disposal**: All cleanup operations
- **Errors**: All caught exceptions

Example log output:
```
I/flutter: [SelectedSessionViewModel] Creating ViewModel for session: 51
I/flutter: [SelectedSessionViewModel] Clearing previous session: 50
I/flutter: [SelectedSessionViewModel] Preparing audio player
I/flutter: [SelectedSessionViewModel] Loading audio from: https://example.com/audio.mp3
I/flutter: [SelectedSessionViewModel] Audio prepared successfully
I/flutter: [SelectedSessionViewModel] Disposing session: 51
I/flutter: [SelectedSessionViewModel] Clearing global audio session
```

## Benefits

1. **No Audio Conflicts**: Only one session can play at a time
2. **Clean Navigation**: Proper cleanup when switching sessions
3. **Memory Efficient**: No leaked subscriptions or players
4. **Better UX**: Smooth transitions without crashes
5. **Debuggable**: Comprehensive logging for troubleshooting
6. **Robust**: Error handling prevents crashes from edge cases

## Related Files Modified

- `lib/ui/session/view_model/selected_session_view_model.dart` - Main fix location
- `lib/services/global_audio_provider.dart` - Already had proper implementation
- `lib/ui/session/widgets/selected_session_screen.dart` - Uses ChangeNotifierProvider correctly

## Future Enhancements

Consider:
1. Adding a loading indicator during session transitions
2. Implementing audio crossfade between sessions
3. Adding session transition animations
4. Caching audio URLs to reduce loading times
5. Implementing audio preloading for smoother transitions
