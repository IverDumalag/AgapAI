import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/notifications/view_model/notification_view_model.dart';
import 'package:agapai/data/models/app_notification.dart';
import 'package:go_router/go_router.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    // Load notifications when the screen is first opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<NotificationViewModel>();
      vm.loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NotificationViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.textDark,
          ),
          tooltip: 'Go back',
        ),
        title: Text(
          'Notifications',
          style: AppTextStyles.titleL(context).copyWith(
            color: AppColors.textDark,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          if (vm.unreadNotificationCount > 0)
            TextButton(
              onPressed: () {
                // Mark all as read functionality
                _showMarkAllReadDialog(context, vm);
              },
              child: Text(
                'Mark all read',
                style: AppTextStyles.bodyM(context).copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
        ],
      ),
      body: vm.isLoading
          ? _buildLoadingState(context)
          : vm.hasError
              ? _buildErrorState(context, vm)
              : vm.notifications.isEmpty
                  ? _buildEmptyState(context)
                  : _buildNotificationsList(context, vm),
    );
  }

  Widget _buildNotificationCard(BuildContext context, AppNotification notification, bool isNew, NotificationViewModel vm) {
    return Semantics(
      label: '${isNew ? "New" : "Read"} notification: ${notification.title}',
      hint: notification.message,
      child: InkWell(
        onTap: () {
          if (isNew) {
            vm.markNotificationAsRead(notification.id.toString());
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isNew ? AppColors.primary.withValues(alpha: 0.02) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isNew ? AppColors.primary.withValues(alpha: 0.1) : AppColors.gray.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Notification icon based on type
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _getNotificationColor(notification.type).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getNotificationIcon(notification.type),
                  color: _getNotificationColor(notification.type),
                  size: 20,
                  semanticLabel: _getNotificationTypeLabel(notification.type),
                ),
              ),
              const SizedBox(width: 12),

              // Notification content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: AppTextStyles.titleS(context).copyWith(
                              color: AppColors.textDark,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (isNew)
                          Semantics(
                            label: 'Unread notification indicator',
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Color(0xFF007AFF), // iOS blue
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.message,
                      style: AppTextStyles.bodyS(context).copyWith(
                        color: AppColors.textDark,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _formatTimestamp(notification.createdAt),
                      style: AppTextStyles.labelS(context).copyWith(
                        color: AppColors.gray,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Semantics(
      label: 'No notifications available',
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.notifications_none_outlined,
                size: 80,
                color: AppColors.gray.withValues(alpha: 0.5),
                semanticLabel: 'Empty notifications icon',
              ),
              const SizedBox(height: 24),
              Text(
                'No notifications yet',
                style: AppTextStyles.titleM(context).copyWith(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'When you have notifications, they\'ll appear here',
                style: AppTextStyles.bodyM(context).copyWith(
                  color: AppColors.gray,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return Semantics(
      label: 'Loading notifications',
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Loading notifications...',
              style: AppTextStyles.bodyM(context).copyWith(
                color: AppColors.gray,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, NotificationViewModel vm) {
    return Semantics(
      label: 'Error loading notifications',
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 80,
                color: AppColors.gray.withValues(alpha: 0.5),
                semanticLabel: 'Error icon',
              ),
              const SizedBox(height: 24),
              Text(
                vm.error ?? 'Something went wrong',
                style: AppTextStyles.titleM(context).copyWith(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Please check your connection and try again',
                style: AppTextStyles.bodyM(context).copyWith(
                  color: AppColors.gray,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () {
                  vm.clearError();
                  vm.loadNotifications();
                },
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationsList(BuildContext context, NotificationViewModel vm) {
    return vm.notifications.isEmpty
        ? _buildEmptyState(context)
        : RefreshIndicator(
            onRefresh: vm.refresh,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),

                  // New notifications section
                  if (vm.newNotifications.isNotEmpty) ...[
                    Semantics(
                      header: true,
                      child: Text(
                        'New',
                        style: AppTextStyles.titleM(context).copyWith(
                          color: AppColors.textDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...vm.newNotifications.map((notification) =>
                        _buildNotificationCard(context, notification, true, vm)),
                    const SizedBox(height: 20),
                  ],

                  // Earlier notifications section
                  if (vm.earlierNotifications.isNotEmpty) ...[
                    Semantics(
                      header: true,
                      child: Text(
                        'Earlier',
                        style: AppTextStyles.titleM(context).copyWith(
                          color: AppColors.textDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...vm.earlierNotifications.map((notification) =>
                        _buildNotificationCard(context, notification, false, vm)),
                    const SizedBox(height: 20),
                  ],
                ],
              ),
            ),
          );
  }

  void _showMarkAllReadDialog(BuildContext context, NotificationViewModel vm) {
    if (vm.unreadNotificationCount == 0) return;
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Mark all as read?',
            style: AppTextStyles.titleM(context).copyWith(
              color: AppColors.textDark,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            'This will mark all ${vm.unreadNotificationCount} notifications as read.',
            style: AppTextStyles.bodyM(context).copyWith(
              color: AppColors.gray,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: AppTextStyles.bodyM(context).copyWith(
                  color: AppColors.gray,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                vm.markAllNotificationsAsRead();
                Navigator.of(context).pop();
              },
              child: Text(
                'Mark all read',
                style: AppTextStyles.bodyM(context).copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  IconData _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.achievement:
        return Icons.emoji_events_outlined;
      case NotificationType.sessionComplete:
        return Icons.check_circle_outline;
      case NotificationType.reminder:
        return Icons.access_time_outlined;
      case NotificationType.update:
        return Icons.system_update_outlined;
      case NotificationType.social:
        return Icons.people_outline;
    }
  }

  Color _getNotificationColor(NotificationType type) {
    switch (type) {
      case NotificationType.achievement:
        return const Color(0xFFFFB800); // Gold
      case NotificationType.sessionComplete:
        return const Color(0xFF4CAF50); // Green
      case NotificationType.reminder:
        return const Color(0xFF2196F3); // Blue
      case NotificationType.update:
        return const Color(0xFF9C27B0); // Purple
      case NotificationType.social:
        return const Color(0xFFFF5722); // Orange
    }
  }

  String _getNotificationTypeLabel(NotificationType type) {
    switch (type) {
      case NotificationType.achievement:
        return 'Achievement notification';
      case NotificationType.sessionComplete:
        return 'Session completion notification';
      case NotificationType.reminder:
        return 'Reminder notification';
      case NotificationType.update:
        return 'Update notification';
      case NotificationType.social:
        return 'Social notification';
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }
}