import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import 'package:fl_chart/fl_chart.dart';

import 'package:agapai/ui/profile/view_model/profile_tab_view_model.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/routing/routes.dart';
import 'package:agapai/ui/profile/widgets/edit_profile_dialog.dart';
import 'package:agapai/ui/activity/view_model/activity_view_model.dart';
import 'package:agapai/data/models/activity_item.dart';

class ProfileTabScreen extends StatefulWidget {
  const ProfileTabScreen({super.key});

  @override
  State<ProfileTabScreen> createState() => _ProfileTabScreenState();
}

class _ProfileTabScreenState extends State<ProfileTabScreen> {
  late ActivityViewModel _activityViewModel;

  @override
  void initState() {
    super.initState();
    _activityViewModel = ActivityViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileTabViewModel>().loadUserProfile();
      _activityViewModel.loadInitial(recentDays: 30); // Load recent 30 days of activity
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: context.read<ProfileTabViewModel>()),
        ChangeNotifierProvider.value(value: _activityViewModel),
      ],
      child: Selector<ProfileTabViewModel, (bool, String?)>(
        selector: (context, vm) => (vm.isLoading, vm.error),
        builder: (context, loadingError, child) {
          final (isLoading, error) = loadingError;

          if (isLoading) {
            // Accessible skeleton loading matching real data load time
            return _ProfileSkeleton();
          }

          if (error != null) {
            return Scaffold(
              backgroundColor: AppColors.white,
              body: SafeArea(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                        const SizedBox(height: 16),
                        Text(
                          'Error loading profile',
                          style: AppTextStyles.titleL(context).copyWith(
                            color: AppColors.textDark,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          error,
                          style: AppTextStyles.bodyM(context).copyWith(color: AppColors.gray),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        Semantics(
                          button: true,
                          label: 'Retry loading profile',
                          child: ElevatedButton(
                            onPressed: () => context.read<ProfileTabViewModel>().loadUserProfile(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.white,
                              minimumSize: const Size.fromHeight(48),
                            ),
                            child: const Text('Retry'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          return _buildProfileContent(context);
        },
      ),
    );
  }

  Widget _buildProfileContent(BuildContext context) {
    final profileVm = context.read<ProfileTabViewModel>();
    final activityVm = context.read<ActivityViewModel>();
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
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
              'Profile',
              style: AppTextStyles.titleL(context).copyWith(
                color: AppColors.textDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        actions: [
          Semantics(
            button: true,
            label: 'Log out',
            child: IconButton(
              icon: const Icon(Icons.logout, color: Colors.red),
              tooltip: 'Log out',
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Confirm Logout'),
                    content: const Text('Are you sure you want to log out?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
                      TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Logout')),
                    ],
                  ),
                );
                if (confirm == true && context.mounted) {
                  final success = await profileVm.logout();
                  if (success) {
                    if (context.mounted) context.go(AppRoutes.login);
                  } else {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Logout failed. Please try again.')),
                      );
                    }
                  }
                }
              },
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: AppColors.gray.withValues(alpha: 0.1), height: 1.0),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => profileVm.loadUserProfile(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 28),
                      _buildProfileSection(context, profileVm),
                      const SizedBox(height: 32),

                      // Quick Overview Stats
                      RepaintBoundary(
                        child: Semantics(
                          excludeSemantics: true,
                          child: _buildMainStats(context, profileVm),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Points & Streaks - Prominent gamification section
                      RepaintBoundary(
                        child: Semantics(
                          excludeSemantics: true,
                          child: _PointsSection(vm: profileVm),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Recent Activity Feed
                      RepaintBoundary(
                        child: Semantics(
                          excludeSemantics: true,
                          child: _buildActivitySection(context, profileVm, activityVm),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Detailed Statistics (cards only)
                      RepaintBoundary(
                        child: Semantics(
                          excludeSemantics: true,
                          child: _buildStatisticsCards(context, profileVm),
                        ),
                      ),
                    ],
                  ),
                ),
                // Full-width charts section
                RepaintBoundary(
                  child: Semantics(
                    excludeSemantics: true,
                    child: _buildStatisticsCharts(context, profileVm),
                  ),
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileSection(BuildContext context, ProfileTabViewModel vm) {
    final hasAvatar = (vm.avatarUrl != null && vm.avatarUrl!.isNotEmpty);

    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Semantics(
              label: 'Edit profile avatar',
              button: true,
              child: GestureDetector(
                onTap: () => _showEditProfileDialog(context, vm),
                child: hasAvatar
                    ? Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.2), width: 2),
                        ),
                        child: ClipOval(
                          child: Image.network(
                            vm.avatarUrl!,
                            width: 120,
                            height: 120,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                _buildDefaultAvatar(vm.firstName, vm.lastName),
                          ),
                        ),
                      )
                    : _buildDefaultAvatar(vm.firstName, vm.lastName),
              ),
            ),
            // New: Remove avatar button  visible only if avatar exists
            if (hasAvatar)
              Positioned(
                top: -4,
                right: -4,
                child: Tooltip(
                  message: 'Remove photo',
                  child: Semantics(
                    label: 'Remove profile photo',
                    button: true,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Remove Photo'),
                              content: const Text('Do you want to remove your profile photo?'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Remove')),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            final ok = await vm.removeAvatar();
                            if (!ok && mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(vm.error ?? 'Failed to remove avatar')),
                              );
                            }
                            if (ok && mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Profile photo removed')),
                              );
                            }
                            setState(() {});
                          }
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.red.shade400,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.white, width: 3),
                          ),
                          child: const Icon(Icons.close, color: AppColors.white, size: 18),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            // Edit pencil (maintained)
            Positioned(
              bottom: 0,
              right: 0,
              child: GestureDetector(
                onTap: () => _showEditProfileDialog(context, vm),
                child: Container(
                  width: 40, // 48x48 total tap target with padding
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 3),
                  ),
                  child: const Icon(Icons.edit, color: AppColors.white, size: 20),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          vm.fullName,
          style: AppTextStyles.h5(context).copyWith(
            color: AppColors.textDark,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          vm.joinDateFormatted,
          style: AppTextStyles.bodyM(context).copyWith(color: AppColors.gray),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildMainStats(BuildContext context, ProfileTabViewModel vm) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStatItem(context, vm.totalSessions.toString(), 'Sessions', semantic: 'Total sessions'),
        _buildStatItem(context, vm.totalPlays.toString(), 'Listens', semantic: 'Total listens'),
        _buildStatItem(context, '${vm.avgAccuracy}%', 'Avg. Accuracy', semantic: 'Average accuracy'),
      ],
    );
  }

  Widget _buildStatItem(BuildContext context, String value, String label, {String? semantic}) {
    return Semantics(
      label: semantic ?? label,
      child: Column(
        children: [
          Text(
            value,
            style: AppTextStyles.h4(context).copyWith(
              color: AppColors.textDark,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: AppTextStyles.bodyM(context).copyWith(color: AppColors.gray)),
        ],
      ),
    );
  }

  Widget _buildStatisticsCards(BuildContext context, ProfileTabViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Statistics',
          style: AppTextStyles.titleL(context).copyWith(
            color: AppColors.textDark,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.2,
          children: [
            _buildStatCard(context, Icons.calendar_today, 'Recent Activity', '${vm.recentSessions} sessions', 'this week'),
            _buildStatCard(context, Icons.bar_chart, 'Favorite Category', vm.mostActiveCategory, '${vm.categorySessionCount} sessions'),
            _buildStatCard(context, Icons.emoji_events, 'Best Overall Score', '${vm.bestAccuracyScore}%', vm.bestAccuracySubject),
            _buildStatCard(context, Icons.play_arrow, 'Top Listened Session', vm.topPlayedSession, '${vm.topSessionPlays} listens'),
          ],
        ),
      ],
    );
  }

  Widget _buildStatisticsCharts(BuildContext context, ProfileTabViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 32),
        // Performance Trends Charts - full width
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Performance Trends',
            style: AppTextStyles.titleL(context).copyWith(
              color: AppColors.textDark,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _buildPerformanceTrendsCharts(context, vm),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    IconData icon,
    String title,
    String value,
    String subtitle,
  ) {
    return Semantics(
      container: true,
      label: '$title: $value, $subtitle',
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.primary, size: 24),
            const SizedBox(height: 8),
            Text(
              title,
              style: AppTextStyles.bodyS(context).copyWith(color: AppColors.gray),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: AppTextStyles.titleM(context).copyWith(
                color: AppColors.textDark,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              subtitle,
              style: AppTextStyles.bodyS(context).copyWith(color: AppColors.gray),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultAvatar(String firstName, String lastName) {
    final initial = (firstName.isNotEmpty ? firstName[0] : '') +
        (lastName.isNotEmpty ? lastName[0] : '');
    final displayInitial = initial.isNotEmpty ? initial.toUpperCase() : '?';

    return Container(
      width: 120,
      height: 120,
      decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
      child: Center(
        child: Text(
          displayInitial,
          style: AppTextStyles.h3(context).copyWith(color: AppColors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context, ProfileTabViewModel vm) {
    showDialog(context: context, builder: (context) => EditProfileDialog(viewModel: vm));
  }

  Widget _buildEmptyChartPlaceholder(BuildContext context, String title, String message) {
    return Container(
      height: 355, // Consistent height with other chart containers
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gray.withOpacity(0.1)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.trending_up,
              size: 32,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: AppTextStyles.bodyL(context).copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: AppTextStyles.bodyS(context).copyWith(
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
              'Start a session to see trends',
              style: AppTextStyles.bodyS(context).copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklySessionsChart(BuildContext context, List<int> weeklySessions) {
    final maxSessions = weeklySessions.isNotEmpty ? weeklySessions.reduce((a, b) => a > b ? a : b) : 0;
    final maxY = maxSessions > 0 ? (maxSessions * 1.2).ceil() : 5;

    // Calculate trend
    final hasTrend = weeklySessions.length >= 2;
    final recentAvg = hasTrend ? weeklySessions.sublist(max(0, weeklySessions.length - 3)).reduce((a, b) => a + b) / min(3, weeklySessions.length) : 0.0;
    final earlierAvg = hasTrend && weeklySessions.length > 3 ? weeklySessions.sublist(0, weeklySessions.length - 3).reduce((a, b) => a + b) / (weeklySessions.length - 3) : 0.0;
    final isTrendingUp = hasTrend && recentAvg > earlierAvg * 1.1;
    final isTrendingDown = hasTrend && recentAvg < earlierAvg * 0.9;

    return Container(
      height: 350, // Reduced to prevent overflow
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gray.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Weekly Sessions',
                style: AppTextStyles.bodyL(context).copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              if (hasTrend && (isTrendingUp || isTrendingDown)) ...[
                const SizedBox(width: 8),
                Icon(
                  isTrendingUp ? Icons.trending_up : Icons.trending_down,
                  size: 16,
                  color: isTrendingUp ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 4),
                Text(
                  isTrendingUp ? 'Up' : 'Down',
                  style: AppTextStyles.bodyS(context).copyWith(
                    color: isTrendingUp ? Colors.green : Colors.red,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 270, // Reduced to prevent overflow
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxY / 4,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: AppColors.gray.withOpacity(0.15),
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 2,
                      getTitlesWidget: (value, meta) {
                        final weekIndex = value.toInt();
                        if (weekIndex >= 0 && weekIndex < weeklySessions.length && weekIndex % 2 == 0) {
                          return Text(
                            '${weekIndex + 1}w',
                            style: AppTextStyles.bodyS(context).copyWith(
                              color: AppColors.gray,
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: maxY / 4,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: AppTextStyles.bodyS(context).copyWith(
                            color: AppColors.gray,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: weeklySessions.length.toDouble() - 1,
                minY: 0,
                maxY: maxY.toDouble(),
                lineBarsData: [
                  LineChartBarData(
                    spots: List.generate(
                      weeklySessions.length,
                      (index) => FlSpot(index.toDouble(), weeklySessions[index].toDouble()),
                    ),
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 4,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 4,
                          color: AppColors.primary,
                          strokeWidth: 2,
                          strokeColor: AppColors.white,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.primary.withOpacity(0.08),
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary.withOpacity(0.15),
                          AppColors.primary.withOpacity(0.02),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccuracyChart(BuildContext context, List<double> accuracyHistory) {
    final maxAccuracy = accuracyHistory.isNotEmpty ? accuracyHistory.reduce((a, b) => a > b ? a : b) : 0.0;
    final minAccuracy = accuracyHistory.isNotEmpty ? accuracyHistory.reduce((a, b) => a < b ? a : b) : 0.0;
    final range = maxAccuracy - minAccuracy;
    final padding = range * 0.1;
    final minY = (minAccuracy - padding).clamp(0.0, 100.0);
    final maxY = (maxAccuracy + padding).clamp(0.0, 100.0);

    return Container(
      height: 350, // Reduced to prevent overflow
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gray.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Accuracy Trend (%)',
            style: AppTextStyles.bodyL(context).copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.gray,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 270, // Reduced to prevent overflow
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 20,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: AppColors.gray.withOpacity(0.2),
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 2,
                      getTitlesWidget: (value, meta) {
                        final weekIndex = value.toInt();
                        if (weekIndex >= 0 && weekIndex < accuracyHistory.length && weekIndex % 2 == 0) {
                          return Text(
                            '${weekIndex + 1}w',
                            style: AppTextStyles.bodyS(context).copyWith(
                              color: AppColors.gray,
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 20,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '${value.toInt()}%',
                          style: AppTextStyles.bodyS(context).copyWith(
                            color: AppColors.gray,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: accuracyHistory.length.toDouble() - 1,
                minY: minY,
                maxY: maxY,
                lineBarsData: [
                  LineChartBarData(
                    spots: List.generate(
                      accuracyHistory.length,
                      (index) => FlSpot(index.toDouble(), accuracyHistory[index]),
                    ),
                    isCurved: true,
                    color: Colors.green,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: Colors.green.withOpacity(0.1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceTrendsCharts(BuildContext context, ProfileTabViewModel vm) {
    final weeklySessions = vm.weeklySessions;
    final accuracyHistory = vm.accuracyHistory;

    // Always show the section if we have any data or if we're not loading
    final showAnything = weeklySessions.isNotEmpty || accuracyHistory.isNotEmpty || !vm.isLoading;
    if (!showAnything) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (weeklySessions.isNotEmpty) ...[
          _buildWeeklySessionsChart(context, weeklySessions),
          const SizedBox(height: 24),
        ] else if (!vm.isLoading) ...[
          _buildEmptyChartPlaceholder(context, 'Weekly Sessions', 'Complete more sessions to see your activity trends'),
          const SizedBox(height: 24),
        ],
        if (accuracyHistory.isNotEmpty) ...[
          _buildAccuracyChart(context, accuracyHistory),
        ] else if (!vm.isLoading) ...[
          _buildEmptyChartPlaceholder(context, 'Accuracy Trend', 'Complete more assessments to see your accuracy trends'),
        ],
      ],
    );
  }

  Widget _buildActivitySection(BuildContext context, ProfileTabViewModel vm, ActivityViewModel activityVm) {
    final activities = activityVm.items.take(5).toList(); // Show only first 5 activities

    if (activityVm.isLoading && activities.isEmpty) {
      return RepaintBoundary(
        child: Semantics(
          excludeSemantics: true,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.timeline,
                    size: 32,
                    color: AppColors.primary,
                  ),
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
          ),
        ),
      );
    }

    if (activities.isEmpty && !activityVm.isLoading) {
      return RepaintBoundary(
        child: Semantics(
          excludeSemantics: true,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.timeline,
                    size: 32,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'No Recent Activity',
                  style: AppTextStyles.bodyL(context).copyWith(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your activity history will appear here once you start using the app',
                  style: AppTextStyles.bodyS(context).copyWith(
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
        ),
      );
    }

    return RepaintBoundary(
      child: Semantics(
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section header matching other sections
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Activity',
                  style: AppTextStyles.titleL(context).copyWith(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Semantics(
                  button: true,
                  label: 'View all activity',
                  child: TextButton.icon(
                    onPressed: () => context.push(AppRoutes.activityLog),
                    icon: Icon(Icons.arrow_forward, color: AppColors.primary, size: 16),
                    label: Text(
                      'View All',
                      style: AppTextStyles.bodyM(context).copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Activity list container with consistent styling
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.lightgray.withOpacity(0.5)),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.gray.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: activities.map((activity) => Column(
                  children: [
                    _buildActivityItem(context, activity),
                    if (activity != activities.last)
                      Divider(
                        height: 1,
                        color: AppColors.lightgray.withOpacity(0.3),
                        indent: 72, // Align with text content
                      ),
                  ],
                )).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(BuildContext context, ActivityItem activity) {
    final timeStr = _formatActivityTime(activity.eventTime);

    // For score activities, use numeric overall score from extra if available
    final displayMessage = activity.source == ActivitySource.score && activity.extra['overall'] is num
        ? 'Overall ${(activity.extra['overall'] as num).round()}'
        : activity.message;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
}

// =======================
// Skeleton while loading
// =======================
class _ProfileSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final shimmerBase = Colors.grey.shade300;
    final shimmerHighlight = Colors.grey.shade100;

    Widget bar({double width = 120, double height = 16, double radius = 8}) {
      return Shimmer.fromColors(
        baseColor: shimmerBase,
        highlightColor: shimmerHighlight,
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(color: shimmerBase, borderRadius: BorderRadius.circular(radius)),
        ),
      );
    }

    Widget circle({double size = 120}) {
      return Shimmer.fromColors(
        baseColor: shimmerBase,
        highlightColor: shimmerHighlight,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: shimmerBase, shape: BoxShape.circle),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Row(children: [
          const SizedBox(width: 16),
          bar(width: 26, height: 26, radius: 6),
          const SizedBox(width: 12),
          bar(width: 100, height: 20),
        ]),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.gray.withOpacity(0.1)),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(children: [
              const SizedBox(height: 28),
              circle(),
              const SizedBox(height: 12),
              bar(width: 160),
              const SizedBox(height: 8),
              bar(width: 120),
              const SizedBox(height: 24),
              Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                bar(width: 60), bar(width: 60), bar(width: 60),
              ]),
              const SizedBox(height: 24),
              // skeleton cards - now 4 cards instead of 6
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.2,
                children: List.generate(
                  4,
                  (_) => Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        bar(width: 24, height: 24, radius: 12),
                        const SizedBox(height: 8),
                        bar(width: 80),
                        const SizedBox(height: 8),
                        bar(width: 90, height: 18),
                        const SizedBox(height: 4),
                        bar(width: 70),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 100),
            ]),
          ),
        ),
      ),
    );
  }
}

// =======================
// Points section
// =======================
class _PointsSection extends StatelessWidget {
  const _PointsSection({required this.vm});
  final ProfileTabViewModel vm;

  @override
  Widget build(BuildContext context) {
    final points = vm.totalPoints;
    final currentStreak = vm.currentStreak;
    final highestStreak = vm.highestStreak;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Points & Streaks',
          style: AppTextStyles.titleL(context).copyWith(
            color: AppColors.textDark,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),

        // Points Balance Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.lightgray.withOpacity(0.5)),
            boxShadow: [
              BoxShadow(
                color: AppColors.gray.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.amber,
                ),
                child: const Icon(Icons.stars, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Balance',
                      style: AppTextStyles.bodyS(context).copyWith(color: AppColors.gray),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$points pts',
                      style: AppTextStyles.titleM(context).copyWith(
                        color: AppColors.textDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Tooltip(
                message: 'Points are earned by completing sessions and achieving high accuracy.',
                child: const Icon(Icons.info_outline, color: Colors.grey),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Daily Check-in Section
        _buildDailyCheckinSection(context, currentStreak, highestStreak),
      ],
    );
  }

  Widget _buildDailyCheckinSection(BuildContext context, int currentStreak, int highestStreak) {
    final timeUntilNext = vm.timeUntilNextStreak;
    final todayActive = vm.streakStatus?.todayActive ?? false;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightgray.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: AppColors.gray.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with streak info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily Check-in',
                    style: AppTextStyles.bodyL(context).copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: todayActive
                          ? Colors.green.withOpacity(0.1)
                          : AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      todayActive ? 'Completed Today!' : '$currentStreak day streak',
                      style: AppTextStyles.bodyS(context).copyWith(
                        color: todayActive ? Colors.green : AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              // Streak fire icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: todayActive
                      ? Colors.green.withOpacity(0.1)
                      : AppColors.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  todayActive ? Icons.check_circle : Icons.local_fire_department,
                  color: todayActive ? Colors.green : AppColors.primary,
                  size: 24,
                ),
              ),
            ],
          ),

          // Timer display when not checked in
          if (!todayActive && timeUntilNext > Duration.zero) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.gray.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.gray.withOpacity(0.2)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.schedule,
                    color: AppColors.gray,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _formatDuration(timeUntilNext),
                    style: AppTextStyles.titleM(context).copyWith(
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'until next check-in',
                    style: AppTextStyles.bodyM(context).copyWith(
                      color: AppColors.gray,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 20),

          // Streak visualization - show last 7 days based on actual data
          Text(
            'This Week',
            style: AppTextStyles.bodyS(context).copyWith(
              color: AppColors.gray,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              final dayOffset = 6 - index; // Show today as last item
              final isToday = dayOffset == 0;
              final isYesterday = dayOffset == 1;

              // Determine if this day was active based on available data
              bool isCompleted = false;
              if (isToday) {
                isCompleted = todayActive;
              } else if (isYesterday && vm.streakStatus?.lastActivity != null) {
                // Check if yesterday's activity date matches yesterday
                final yesterday = DateTime.now().subtract(const Duration(days: 1));
                final lastActivityDate = vm.streakStatus!.lastActivity!;
                isCompleted = lastActivityDate.year == yesterday.year &&
                             lastActivityDate.month == yesterday.month &&
                             lastActivityDate.day == yesterday.day;
              } else if (dayOffset <= currentStreak - 1 && currentStreak > 0) {
                // For older days, assume they were part of the streak if current streak is long enough
                // This is an approximation since we don't have daily data
                isCompleted = true;
              }

              return _buildStreakDay(context, isCompleted, isToday, dayOffset);
            }),
          ),

          const SizedBox(height: 20),

          // Check-in button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: vm.isLoading || todayActive ? null : () async {
                await vm.dailyCheckin();
                // Check if context is still valid before showing snackbar
                if (!context.mounted) return;
                if (vm.error == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Check-in completed! Keep up the streak!'),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 3),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(vm.error!),
                      backgroundColor: Colors.red,
                      duration: const Duration(seconds: 4),
                      action: SnackBarAction(
                        label: 'Dismiss',
                        textColor: Colors.white,
                        onPressed: () => vm.clearError(),
                      ),
                    ),
                  );
                }
              },
              icon: vm.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Icon(todayActive ? Icons.check_circle : Icons.add),
              label: Text(vm.isLoading ? 'Checking in...' : (todayActive ? 'Already Checked In' : 'Check-in Today')),
              style: ElevatedButton.styleFrom(
                backgroundColor: todayActive ? Colors.green : AppColors.primary,
                foregroundColor: AppColors.white,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: todayActive ? 0 : 2,
              ),
            ),
          ),

          // Error display
          if (vm.error != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      vm.error!,
                      style: AppTextStyles.bodyS(context).copyWith(
                        color: Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => vm.clearError(),
                    icon: const Icon(Icons.close, color: Colors.red, size: 16),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
          ],

          if (highestStreak > 0) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.emoji_events,
                  color: Colors.amber,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  'Personal best: $highestStreak days',
                  style: AppTextStyles.bodyS(context).copyWith(
                    color: AppColors.gray,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStreakDay(BuildContext context, bool isCompleted, bool isToday, int dayOffset) {
    final dayNames = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    final dayIndex = (DateTime.now().weekday - 1 + (6 - dayOffset)) % 7;

    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCompleted
                ? AppColors.primary
                : isToday
                    ? AppColors.primary.withOpacity(0.2)
                    : AppColors.gray.withOpacity(0.1),
            border: isToday && !isCompleted
                ? Border.all(color: AppColors.primary, width: 2)
                : null,
          ),
          child: Center(
            child: isCompleted
                ? const Icon(
                    Icons.check,
                    color: AppColors.white,
                    size: 16,
                  )
                : Text(
                    dayNames[dayIndex],
                    style: AppTextStyles.bodyS(context).copyWith(
                      color: isToday && !isCompleted
                          ? AppColors.primary
                          : AppColors.gray,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          dayOffset == 0 ? 'Today' : '${dayOffset}d ago',
          style: AppTextStyles.bodyS(context).copyWith(
            color: AppColors.gray,
          ),
        ),
      ],
    );
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
  }
}
