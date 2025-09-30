import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import 'package:fl_chart/fl_chart.dart';

import 'package:agapai/ui/profile/view_model/profile_tab_view_model.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/routing/routes.dart';
import 'package:agapai/data/services/profile_services.dart';
import 'package:agapai/domain/models/points_model.dart';

class ProfileTabScreen extends StatefulWidget {
  const ProfileTabScreen({super.key});

  @override
  State<ProfileTabScreen> createState() => _ProfileTabScreenState();
}

class _ProfileTabScreenState extends State<ProfileTabScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileTabViewModel>().loadUserProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileTabViewModel>(
      builder: (context, vm, child) {
        if (vm.isLoading) {
          // Accessible skeleton loading matching real data load time
          return _ProfileSkeleton();
        }

        if (vm.error != null) {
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
                        vm.error!,
                        style: AppTextStyles.bodyM(context).copyWith(color: AppColors.gray),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      Semantics(
                        button: true,
                        label: 'Retry loading profile',
                        child: ElevatedButton(
                          onPressed: vm.loadUserProfile,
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

        return _buildProfileContent(context, vm);
      },
    );
  }

  Widget _buildProfileContent(BuildContext context, ProfileTabViewModel vm) {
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
                  final success = await vm.logout();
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
          child: Container(color: AppColors.gray.withOpacity(0.1), height: 1.0),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => vm.loadUserProfile(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const SizedBox(height: 28),
                  _buildProfileSection(context, vm),
                  const SizedBox(height: 28),
                  _buildMainStats(context, vm),
                  const SizedBox(height: 28),
                  _StatsCharts(vm: vm), // New: small visual charts (hidden if no data)
                  const SizedBox(height: 28),
                  _buildStatisticsSection(context, vm),
                  const SizedBox(height: 28),
                  _PointsSection(vm: vm), // New: points & history
                  const SizedBox(height: 100),
                ],
              ),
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
                          border: Border.all(color: AppColors.primary.withOpacity(0.2), width: 2),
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
        _buildStatItem(context, vm.totalPlays.toString(), 'Plays', semantic: 'Total plays'),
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

  Widget _buildStatisticsSection(BuildContext context, ProfileTabViewModel vm) {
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
            _buildStatCard(context, Icons.bar_chart, 'Most Active Category', vm.mostActiveCategory, '${vm.categorySessionCount} sessions'),
            _buildStatCard(context, Icons.emoji_events, 'Best Accuracy Score', '${vm.bestAccuracyScore}%', vm.bestAccuracySubject),
            _buildStatCard(context, Icons.play_arrow, 'Top Played Session', vm.topPlayedSession, '${vm.topSessionPlays} plays'),
            _buildStatCard(context, Icons.bookmark, 'Saved Categories', vm.savedCategories.toString(), 'bookmarked'),
            _buildStatCard(context, Icons.trending_up, 'Accuracy Trend', '+${vm.accuracyTrend}%', 'this week'),
          ],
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
              // skeleton cards
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.2,
                children: List.generate(
                  6,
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
// Simple charts section
// =======================
class _StatsCharts extends StatelessWidget {
  const _StatsCharts({required this.vm});
  final ProfileTabViewModel vm;

  @override
  Widget build(BuildContext context) {
    final weeklySessions = vm.weeklySessions;
    final accuracyHistory = vm.accuracyHistory;

    final showAnything = weeklySessions.isNotEmpty || accuracyHistory.isNotEmpty;
    if (!showAnything) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Performance Trends',
          style: AppTextStyles.h4(context).copyWith(
            color: AppColors.gray,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        if (weeklySessions.isNotEmpty) ...[
          _buildWeeklySessionsChart(context, weeklySessions),
          const SizedBox(height: 24),
        ],
        if (accuracyHistory.isNotEmpty) ...[
          _buildAccuracyChart(context, accuracyHistory),
        ],
      ],
    );
  }

  Widget _buildWeeklySessionsChart(BuildContext context, List<int> weeklySessions) {
    final maxSessions = weeklySessions.isNotEmpty ? weeklySessions.reduce((a, b) => a > b ? a : b) : 0;
    final maxY = maxSessions > 0 ? (maxSessions * 1.2).ceil() : 5;

    return Container(
      height: 200,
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
            'Weekly Sessions',
            style: AppTextStyles.bodyL(context).copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.gray,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxY / 4,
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
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.primary.withOpacity(0.1),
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
      height: 200,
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
          Expanded(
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
}

// =======================
// Points section
// =======================
class _PointsSection extends StatelessWidget {
  const _PointsSection({required this.vm});
  final ProfileTabViewModel vm;

  @override
  Widget build(BuildContext context) {
    // Use totalPoints from ViewModel
    final points = vm.totalPoints;
    final pointHistory = vm.pointHistory;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Points',
          style: AppTextStyles.titleL(context).copyWith(
            color: AppColors.textDark,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(16)),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.amber),
                child: const Icon(Icons.stars, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Current Balance', style: AppTextStyles.bodyS(context).copyWith(color: AppColors.gray)),
                  const SizedBox(height: 2),
                  Text(
                    '$points pts',
                    style: AppTextStyles.titleM(context).copyWith(
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ]),
              ),
              Tooltip(
                message: 'Points are earned by completing sessions and achieving high accuracy.',
                child: const Icon(Icons.info_outline, color: Colors.grey),
              ),
            ],
          ),
        ),
        if (pointHistory.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            'Recent Activity',
            style: AppTextStyles.bodyL(context).copyWith(
              color: AppColors.gray,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          ...pointHistory.map((point) => _buildPointHistoryItem(context, point)),
        ],
      ],
    );
  }

  Widget _buildPointHistoryItem(BuildContext context, PointsModel point) {
    final isPositive = point.points > 0;
    final dateStr = _formatDate(point.dateAwarded);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightgray),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isPositive ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPositive ? Icons.add : Icons.remove,
              color: isPositive ? Colors.green : Colors.red,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  point.activityName,
                  style: AppTextStyles.bodyM(context).copyWith(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  dateStr,
                  style: AppTextStyles.bodyS(context).copyWith(
                    color: AppColors.gray,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${isPositive ? '+' : ''}${point.points}',
            style: AppTextStyles.bodyM(context).copyWith(
              color: isPositive ? Colors.green : Colors.red,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.month}/${date.day}/${date.year}';
    }
  }
}

// =======================
// Edit Dialog (tweaked)
// =======================
class EditProfileDialog extends StatefulWidget {
  final ProfileTabViewModel viewModel;

  const EditProfileDialog({super.key, required this.viewModel});

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _usernameController;
  bool _isLoading = false;
  String? _errorMessage;
  bool _avatarLoadedSuccessfully = false;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(text: widget.viewModel.firstName);
    _lastNameController = TextEditingController(text: widget.viewModel.lastName);
    _usernameController = TextEditingController(text: widget.viewModel.username);
    _avatarLoadedSuccessfully = widget.viewModel.avatarUrl != null && widget.viewModel.avatarUrl!.isNotEmpty;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  Widget _buildDefaultAvatarDialog(String firstName, String lastName) {
    final initial = (firstName.isNotEmpty ? firstName[0] : '') +
        (lastName.isNotEmpty ? lastName[0] : '');
    final displayInitial = initial.isNotEmpty ? initial.toUpperCase() : '?';

    return Container(
      width: 100,
      height: 100,
      decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
      child: Center(
        child: Text(
          displayInitial,
          style: AppTextStyles.h4(context).copyWith(color: AppColors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  void _showError(String message) => setState(() => _errorMessage = message);
  void _clearError() => setState(() => _errorMessage = null);

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;
    final availableHeight = screenHeight - keyboardHeight - 48;

    final hasAvatar = widget.viewModel.avatarUrl != null && widget.viewModel.avatarUrl!.isNotEmpty;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: availableHeight * 0.9),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(
                    'Edit Profile',
                    style: AppTextStyles.titleL(context).copyWith(color: AppColors.textDark, fontWeight: FontWeight.w600),
                  ),
                  IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close)),
                ]),
                const SizedBox(height: 16),

                if (_errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.withOpacity(0.25)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: AppTextStyles.bodyM(context).copyWith(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Avatar
                Center(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primary.withOpacity(0.2), width: 2),
                        ),
                        child: (hasAvatar)
                            ? ClipOval(
                                child: Image.network(
                                  widget.viewModel.avatarUrl!,
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                  loadingBuilder: (context, child, loadingProgress) {
                                    if (loadingProgress == null) {
                                      WidgetsBinding.instance.addPostFrameCallback((_) {
                                        if (mounted) setState(() => _avatarLoadedSuccessfully = true);
                                      });
                                      return child;
                                    }
                                    return child;
                                  },
                                  errorBuilder: (context, error, stackTrace) {
                                    WidgetsBinding.instance.addPostFrameCallback((_) {
                                      if (mounted) setState(() => _avatarLoadedSuccessfully = false);
                                    });
                                    return _buildDefaultAvatarDialog(
                                      _firstNameController.text.trim(),
                                      _lastNameController.text.trim(),
                                    );
                                  },
                                ),
                              )
                            : _buildDefaultAvatarDialog(
                                _firstNameController.text.trim(),
                                _lastNameController.text.trim(),
                              ),
                      ),
                      // Camera - update avatar
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Tooltip(
                          message: 'Change photo',
                          child: GestureDetector(
                            onTap: _updateAvatar,
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.white, width: 2),
                              ),
                              child: const Icon(Icons.camera_alt, color: AppColors.white, size: 16),
                            ),
                          ),
                        ),
                      ),
                      // NEW: Remove avatar  only when existing and loaded
                      if (hasAvatar && _avatarLoadedSuccessfully)
                        Positioned(
                          top: -6,
                          right: 28,
                          child: Tooltip(
                            message: 'Remove photo',
                            child: GestureDetector(
                              onTap: _removeAvatar,
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: Colors.red.shade400,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppColors.white, width: 2),
                                ),
                                child: const Icon(Icons.close, color: AppColors.white, size: 14),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Form fields (Material text fields, min 48px targets)
                TextField(
                  controller: _firstNameController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'First Name',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _lastNameController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Last Name',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _usernameController,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: 'Username',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _saveProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.white,
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                                ),
                              )
                            : const Text('Save'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<bool> _checkUsernameAvailability(String username) async {
    try {
      final profileService = ProfileService();
      final isAvailable = await profileService.isUsernameAvailable(username);
      if (!isAvailable) {
        _showError('Username is already taken');
        return false;
      }
      return true;
    } catch (e) {
      _showError('Error checking username: ${e.toString()}');
      return false;
    }
  }

  Future<void> _updateAvatar() async {
    _clearError();
    setState(() => _isLoading = true);
    try {
      final success = await widget.viewModel.updateAvatar();
      if (success && mounted) {
        setState(() => _avatarLoadedSuccessfully = false); // will re-evaluate on load builder
      } else if (mounted) {
        _showError(widget.viewModel.error ?? 'Failed to update avatar');
      }
    } catch (e) {
      _showError('Error: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _removeAvatar() async {
    _clearError();
    setState(() => _isLoading = true);
    try {
      final success = await widget.viewModel.removeAvatar();
      if (success && mounted) {
        setState(() => _avatarLoadedSuccessfully = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile photo removed')),
        );
      } else if (mounted) {
        _showError(widget.viewModel.error ?? 'Failed to remove avatar');
      }
    } catch (e) {
      _showError('Error: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveProfile() async {
    _clearError();

    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final username = _usernameController.text.trim();

    if (firstName.isEmpty) {
      _showError('First name is required');
      return;
    }
    if (lastName.isEmpty) {
      _showError('Last name is required');
      return;
    }
    if (username.isEmpty) {
      _showError('Username is required');
      return;
    }
    if (username.length < 3) {
      _showError('Username must be at least 3 characters long');
      return;
    }

    if (username != widget.viewModel.username) {
      setState(() => _isLoading = true);
      final isAvailable = await _checkUsernameAvailability(username);
      setState(() => _isLoading = false);
      if (!isAvailable) return;
    }

    setState(() => _isLoading = true);
    try {
      final success = await widget.viewModel.updateProfile(
        firstName: firstName,
        lastName: lastName,
        username: username,
      );

      if (success && mounted) {
        Navigator.of(context).pop();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated successfully!'), backgroundColor: Colors.green),
          );
        }
      } else if (mounted) {
        _showError(widget.viewModel.error ?? 'Failed to update profile');
      }
    } catch (e) {
      _showError('Error: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
