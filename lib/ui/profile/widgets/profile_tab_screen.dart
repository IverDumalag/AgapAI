import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:agapai/ui/home/view_model/home_view_models.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/routing/routes.dart';

class ProfileTabScreen extends StatelessWidget {
  const ProfileTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProfileTabViewModel>();

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Image.asset(
              'assets/images/logo_AgapAI.png',
              height: 26,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 12), // Space between logo and text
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
          IconButton(
            icon: const Icon(
              Icons.logout,
              color: Colors.red,
            ),
            tooltip: 'Log out',
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Confirm Logout'),
                  content: const Text('Are you sure you want to log out?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              );
              if (confirm == true && context.mounted) {
                final success = await vm.logout();
                if (success) {
                  if (context.mounted) {
                    context.go(AppRoutes.login);
                  }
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
        ],
        // Add bottom border
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(
            color: AppColors.gray.withOpacity(0.1), // Border color
            height: 1.0,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 40),
              _buildProfileSection(context, vm),
              const SizedBox(height: 40),
              _buildMainStats(context, vm),
              const SizedBox(height: 40),
              _buildStatisticsSection(context, vm),
              const SizedBox(height: 100), // Extra space for bottom navigation
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileSection(BuildContext context, ProfileTabViewModel vm) {
    return Column(
      children: [
        Stack(
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person,
                size: 60,
                color: AppColors.gray,
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 3),
                ),
                child: const Icon(
                  Icons.edit,
                  color: AppColors.white,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          vm.fullName,
          style: AppTextStyles.h5(context).copyWith(
            color: AppColors.textDark,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          vm.joinDateFormatted,
          style: AppTextStyles.bodyM(context).copyWith(
            color: AppColors.gray,
          ),
        ),
      ],
    );
  }

  Widget _buildMainStats(BuildContext context, ProfileTabViewModel vm) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStatItem(context, vm.totalSessions.toString(), 'Sessions'),
        _buildStatItem(context, vm.totalPlays.toString(), 'Plays'),
        _buildStatItem(context, '${vm.avgAccuracy}%', 'Avg. Accuracy'),
      ],
    );
  }

  Widget _buildStatItem(BuildContext context, String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.h4(context).copyWith(
            color: AppColors.textDark,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTextStyles.bodyM(context).copyWith(
            color: AppColors.gray,
          ),
        ),
      ],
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
        const SizedBox(height: 20),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.2,
          children: [
            _buildStatCard(
              context,
              Icons.calendar_today,
              'Recent Activity',
              '${vm.recentSessions} sessions',
              'this week',
            ),
            _buildStatCard(
              context,
              Icons.bar_chart,
              'Most Active Category',
              vm.mostActiveCategory,
              '${vm.categorySessionCount} sessions',
            ),
            _buildStatCard(
              context,
              Icons.emoji_events,
              'Best Accuracy Score',
              '${vm.bestAccuracyScore}%',
              vm.bestAccuracySubject,
            ),
            _buildStatCard(
              context,
              Icons.play_arrow,
              'Top Played Session',
              vm.topPlayedSession,
              '${vm.topSessionPlays} plays',
            ),
            _buildStatCard(
              context,
              Icons.bookmark,
              'Saved Categories',
              vm.savedCategories.toString(),
              'bookmarked',
            ),
            _buildStatCard(
              context,
              Icons.trending_up,
              'Accuracy Trend',
              '+${vm.accuracyTrend}%',
              'this week',
            ),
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
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: AppColors.primary,
            size: 24,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: AppTextStyles.bodyS(context).copyWith(
              color: AppColors.gray,
            ),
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
            style: AppTextStyles.bodyS(context).copyWith(
              color: AppColors.gray,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
