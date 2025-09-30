import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:agapai/ui/activity/view_model/activity_view_model.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/data/models/activity_item.dart';

class ActivityLogScreen extends StatefulWidget {
  const ActivityLogScreen({super.key});

  @override
  State<ActivityLogScreen> createState() => _ActivityLogScreenState();
}

class _ActivityLogScreenState extends State<ActivityLogScreen> {
  final ScrollController _scrollController = ScrollController();
  late ActivityViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = ActivityViewModel();
    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _vm.loadInitial(); // Load all-time activity
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _vm.loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _vm,
      child: Consumer<ActivityViewModel>(
        builder: (context, vm, child) {
          return Scaffold(
            backgroundColor: AppColors.white,
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              titleSpacing: 0,
              title: Row(
                children: [
                  const SizedBox(width: 16),
                  Semantics(
                    label: 'AgapAI logo',
                    child: Image.asset('assets/images/logo_AgapAI.png', height: 26, fit: BoxFit.contain),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Activity Log',
                    style: AppTextStyles.titleL(context).copyWith(
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
                onPressed: () => context.pop(),
                tooltip: 'Back to Profile',
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1.0),
                child: Container(color: AppColors.gray.withOpacity(0.1), height: 1.0),
              ),
            ),
            body: SafeArea(
              child: vm.isLoading && vm.items.isEmpty
                  ? _buildLoadingView()
                  : vm.items.isEmpty
                      ? _buildEmptyView()
                      : _buildActivityList(vm),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoadingView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
          const SizedBox(height: 16),
          Text(
            'Loading Activity...',
            style: AppTextStyles.bodyL(context).copyWith(
              color: AppColors.textDark,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.timeline,
                size: 40,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Activity Yet',
              style: AppTextStyles.titleL(context).copyWith(
                color: AppColors.textDark,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your activity history will appear here once you start using the app',
              style: AppTextStyles.bodyM(context).copyWith(
                color: AppColors.gray,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Start a session to see activity',
                style: AppTextStyles.bodyS(context).copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityList(ActivityViewModel vm) {
    return RefreshIndicator(
      onRefresh: () => vm.loadInitial(),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        itemCount: vm.items.length + (vm.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == vm.items.length) {
            return _buildLoadingMoreIndicator(vm);
          }
          final showDateSeparator = index == 0 || !_isSameDate(vm.items[index - 1].eventTime, vm.items[index].eventTime);
          return _buildActivityItem(vm.items[index], showDateSeparator);
        },
      ),
    );
  }

  Widget _buildLoadingMoreIndicator(ActivityViewModel vm) {
    return Container(
      padding: const EdgeInsets.all(16),
      alignment: Alignment.center,
      child: const CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
      ),
    );
  }

  Widget _buildActivityItem(ActivityItem activity, bool showDateSeparator) {
    final timeStr = _formatActivityTime(activity.eventTime);

    // For score activities, use numeric overall score from extra if available
    final displayMessage = activity.source == ActivitySource.score && activity.extra['overall'] is num
        ? 'Overall ${(activity.extra['overall'] as num).round()}'
        : activity.message;

    return Column(
      children: [
        if (showDateSeparator) _buildDateSeparator(activity.eventTime),
        Semantics(
          container: true,
          label: '$activity.title, ${displayMessage.isNotEmpty ? displayMessage : 'activity'}, $timeStr',
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _getActivityColor(activity.source).withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _getActivityColor(activity.source).withOpacity(0.2),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    _getActivityIcon(activity.source),
                    color: _getActivityColor(activity.source),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activity.title,
                        style: AppTextStyles.bodyM(context).copyWith(
                          color: AppColors.textDark,
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        displayMessage,
                        style: AppTextStyles.bodyS(context).copyWith(
                          color: AppColors.gray,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.gray.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          timeStr,
                          style: AppTextStyles.bodyS(context).copyWith(
                            color: AppColors.gray.withOpacity(0.8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (activity.points != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: activity.points! > 0
                          ? Colors.green.withOpacity(0.1)
                          : Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: activity.points! > 0
                            ? Colors.green.withOpacity(0.2)
                            : Colors.red.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      '${activity.points! > 0 ? '+' : ''}${activity.points} pts',
                      style: AppTextStyles.bodyL(context).copyWith(
                        color: activity.points! > 0 ? Colors.green : Colors.red,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (activity != _vm.items.last) ...[
          Divider(
            height: 1,
            color: AppColors.lightgray.withOpacity(0.3),
            indent: 80, // Align with text content
          ),
        ],
      ],
    );
  }

  Widget _buildDateSeparator(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final activityDate = DateTime(date.year, date.month, date.day);

    String label;
    if (activityDate == today) {
      label = 'Today';
    } else if (activityDate == today.subtract(const Duration(days: 1))) {
      label = 'Yesterday';
    } else {
      label = DateFormat('MMMM d, y').format(date);
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Expanded(child: Divider(color: AppColors.gray.withOpacity(0.3))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              label,
              style: AppTextStyles.bodyS(context).copyWith(
                color: AppColors.gray,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(child: Divider(color: AppColors.gray.withOpacity(0.3))),
        ],
      ),
    );
  }

  String _formatActivityTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      if (difference.inDays == 1) return '1 day ago';
      if (difference.inDays < 7) return '${difference.inDays} days ago';
      return '${(difference.inDays / 7).floor()} weeks ago';
    } else if (difference.inHours > 0) {
      if (difference.inHours == 1) return '1 hour ago';
      return '${difference.inHours} hours ago';
    } else if (difference.inMinutes > 0) {
      if (difference.inMinutes == 1) return '1 minute ago';
      return '${difference.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }

  Color _getActivityColor(ActivitySource source) {
    switch (source) {
      case ActivitySource.points:
        return Colors.amber;
      case ActivitySource.score:
        return Colors.green;
      case ActivitySource.session:
        return AppColors.primary;
      case ActivitySource.attempt:
        return Colors.blue;
      case ActivitySource.notification:
        return Colors.purple;
    }
  }

  IconData _getActivityIcon(ActivitySource source) {
    switch (source) {
      case ActivitySource.points:
        return Icons.stars;
      case ActivitySource.score:
        return Icons.emoji_events;
      case ActivitySource.session:
        return Icons.play_circle_outline;
      case ActivitySource.attempt:
        return Icons.timeline;
      case ActivitySource.notification:
        return Icons.notifications;
    }
  }

  bool _isSameDate(DateTime date1, DateTime date2) {
    return date1.year == date2.year && date1.month == date2.month && date1.day == date2.day;
  }
}