import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:agapai/ui/profile/view_model/activity_view_model.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/data/models/user_activity.dart';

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
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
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
          return _buildActivityItem(vm.items[index], index == 0);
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

  Widget _buildActivityItem(UserActivity activity, bool isFirst) {
    final timeStr = DateFormat('HH:mm').format(activity.eventTs);

    return Column(
      children: [
        if (!isFirst) _buildDateSeparator(activity.eventDate),
        Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.lightgray.withOpacity(0.3)),
            boxShadow: [
              BoxShadow(
                color: AppColors.gray.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _getActivityColor(activity.type).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getActivityIcon(activity.type),
                  color: _getActivityColor(activity.type),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            activity.title,
                            style: AppTextStyles.bodyM(context).copyWith(
                              color: AppColors.textDark,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          timeStr,
                          style: AppTextStyles.bodyS(context).copyWith(
                            color: AppColors.gray,
                          ),
                        ),
                      ],
                    ),
                    if (activity.message.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        activity.message,
                        style: AppTextStyles.bodyS(context).copyWith(
                          color: AppColors.gray,
                        ),
                      ),
                    ],
                    if (activity.points != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: activity.points! > 0
                              ? Colors.green.withOpacity(0.1)
                              : Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${activity.points! > 0 ? '+' : ''}${activity.points} pts',
                          style: AppTextStyles.bodyS(context).copyWith(
                            color: activity.points! > 0 ? Colors.green : Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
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

  Color _getActivityColor(ActivityType type) {
    switch (type) {
      case ActivityType.points:
        return Colors.amber;
      case ActivityType.score:
        return Colors.green;
      case ActivityType.activity:
        return AppColors.primary;
      case ActivityType.session:
        return Colors.blue;
      case ActivityType.notification:
        return Colors.purple;
      default:
        return AppColors.gray;
    }
  }

  IconData _getActivityIcon(ActivityType type) {
    switch (type) {
      case ActivityType.points:
        return Icons.stars;
      case ActivityType.score:
        return Icons.emoji_events;
      case ActivityType.activity:
        return Icons.timeline;
      case ActivityType.session:
        return Icons.play_circle_outline;
      case ActivityType.notification:
        return Icons.notifications;
      default:
        return Icons.info;
    }
  }
}