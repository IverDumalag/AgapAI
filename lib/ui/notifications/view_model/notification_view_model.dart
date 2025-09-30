import 'package:flutter/material.dart';
import 'package:agapai/data/services/notification_service.dart';
import 'package:agapai/data/models/notification_model.dart';

class NotificationViewModel extends ChangeNotifier {
  final NotificationService _notificationService;

  NotificationViewModel(this._notificationService);

  // Notification data
  List<NotificationItem> _notifications = [];
  bool _isLoading = false;
  bool _isMarkingAllRead = false;
  String? _error;

  // Getters
  List<NotificationItem> get notifications => _notifications;
  List<NotificationItem> get newNotifications =>
      _notifications.where((n) => !n.isRead).toList();
  List<NotificationItem> get earlierNotifications =>
      _notifications.where((n) => n.isRead).toList();
  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;
  bool get isLoading => _isLoading;
  bool get isMarkingAllRead => _isMarkingAllRead;
  String? get error => _error;
  bool get hasError => _error != null;

  /// Load notifications from the backend
  Future<void> loadNotifications() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final notificationModels = await _notificationService.getUserNotifications();
      _notifications = notificationModels.map((model) => model.toNotificationItem()).toList();
    } catch (e) {
      _error = 'Failed to load notifications. Please try again.';
      _notifications = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mark all notifications as read
  Future<void> markAllNotificationsAsRead() async {
    if (_notifications.isEmpty || unreadNotificationCount == 0) return;

    _isMarkingAllRead = true;
    notifyListeners();

    try {
      await _notificationService.markAllNotificationsAsRead();

      // Update local state
      _notifications = _notifications.map((notification) => NotificationItem(
        id: notification.id,
        title: notification.title,
        message: notification.message,
        timestamp: notification.timestamp,
        isRead: true,
        type: notification.type,
        actionUrl: notification.actionUrl,
      )).toList();

      notifyListeners();
    } catch (e) {
      _error = 'Failed to mark notifications as read. Please try again.';
      notifyListeners();
    } finally {
      _isMarkingAllRead = false;
      notifyListeners();
    }
  }

  /// Mark a specific notification as read
  Future<void> markNotificationAsRead(String notificationId) async {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index == -1 || _notifications[index].isRead) return;

    try {
      await _notificationService.markNotificationAsRead(notificationId);

      // Update local state
      final notification = _notifications[index];
      _notifications[index] = NotificationItem(
        id: notification.id,
        title: notification.title,
        message: notification.message,
        timestamp: notification.timestamp,
        isRead: true,
        type: notification.type,
        actionUrl: notification.actionUrl,
      );

      notifyListeners();
    } catch (e) {
      _error = 'Failed to mark notification as read. Please try again.';
      notifyListeners();
    }
  }

  /// Get unread notification count (for badges, etc.)
  Future<int> getUnreadCount() async {
    try {
      return await _notificationService.getUnreadNotificationCount();
    } catch (e) {
      return 0;
    }
  }

  /// Clear any error state
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Refresh notifications
  Future<void> refresh() async {
    await loadNotifications();
  }

  /// Subscribe to realtime notification updates
  Stream<List<NotificationItem>> subscribeToNotifications() {
    return _notificationService.subscribeToNotifications()
        .map((models) => models.map((model) => model.toNotificationItem()).toList())
        .map((items) {
          _notifications = items;
          notifyListeners();
          return items;
        });
  }
}