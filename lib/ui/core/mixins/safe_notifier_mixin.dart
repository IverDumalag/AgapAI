import 'package:flutter/material.dart';

/// Mixin that provides safe notification handling for ViewModels.
/// Prevents "used after being disposed" errors by checking disposal state
/// before calling notifyListeners().
///
/// Usage:
/// ```dart
/// class MyViewModel extends ChangeNotifier with SafeNotifierMixin {
///   void someMethod() {
///     // Do work...
///     safeNotify(); // Use this instead of notifyListeners()
///   }
///
///   @override
///   void dispose() {
///     markDisposed(); // Call this first in dispose()
///     super.dispose();
///   }
/// }
/// ```
mixin SafeNotifierMixin on ChangeNotifier {
  bool _disposed = false;

  /// Check if this notifier has been disposed
  bool get isDisposed => _disposed;

  /// Mark this notifier as disposed.
  /// Call this at the beginning of your dispose() method.
  void markDisposed() {
    _disposed = true;
  }

  /// Safely call notifyListeners() only if not disposed.
  /// Use this instead of calling notifyListeners() directly.
  void safeNotify() {
    if (!_disposed && hasListeners) {
      notifyListeners();
    }
  }
}
