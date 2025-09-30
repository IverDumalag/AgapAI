import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:agapai/ui/profile/view_model/public_profile_view_model.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';

class PublicProfileScreen extends StatefulWidget {
  final String userId;

  const PublicProfileScreen({super.key, required this.userId});

  @override
  State<PublicProfileScreen> createState() => _PublicProfileScreenState();
}

class _PublicProfileScreenState extends State<PublicProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PublicProfileViewModel(widget.userId),
      child: const _PublicProfileContent(),
    );
  }
}

class _PublicProfileContent extends StatelessWidget {
  const _PublicProfileContent();

  @override
  Widget build(BuildContext context) {
    return Consumer<PublicProfileViewModel>(
      builder: (context, vm, child) {
        if (vm.isLoading) {
          return Scaffold(
            backgroundColor: AppColors.white,
            appBar: AppBar(
              backgroundColor: Colors.white,
              title: Text(
                'Profile',
                style: AppTextStyles.titleL(context).copyWith(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
                onPressed: () => context.pop(),
              ),
            ),
            body: const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            ),
          );
        }

        if (vm.error != null) {
          return Scaffold(
            backgroundColor: AppColors.white,
            appBar: AppBar(
              backgroundColor: Colors.white,
              title: Text(
                'Profile',
                style: AppTextStyles.titleL(context).copyWith(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
                onPressed: () => context.pop(),
              ),
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Unable to load profile',
                    style: AppTextStyles.titleL(context).copyWith(
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      vm.error!,
                      style: AppTextStyles.bodyM(context).copyWith(
                        color: AppColors.gray,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32.0),
                    child: ElevatedButton(
                      onPressed: () => vm.loadPublicProfile(vm.profile?['user_id'] ?? ''),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                      ),
                      child: const Text('Retry'),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return _buildProfileContent(context, vm);
      },
    );
  }

  Widget _buildProfileContent(BuildContext context, PublicProfileViewModel vm) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          'Profile',
          style: AppTextStyles.titleL(context).copyWith(
            color: AppColors.textDark,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => context.pop(),
        ),
        // Add bottom border
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(
            color: AppColors.gray.withOpacity(0.1),
            height: 1.0,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await vm.loadPublicProfile(vm.profile?['user_id'] ?? '');
        },
        child: SingleChildScrollView(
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
      ),
    );
  }

  Widget _buildProfileSection(BuildContext context, PublicProfileViewModel vm) {
    return Column(
      children: [
        vm.avatarUrl != null
            ? Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primary.withOpacity(0.2),
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: Image.network(
                    vm.avatarUrl!,
                    width: 120,
                    height: 120,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _buildDefaultAvatar(context, vm.firstName, vm.lastName);
                    },
                  ),
                ),
              )
            : _buildDefaultAvatar(context, vm.firstName, vm.lastName),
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

  Widget _buildMainStats(BuildContext context, PublicProfileViewModel vm) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStatItem(context, vm.totalSessions.toString(), 'Sessions'),
        _buildStatItem(context, vm.totalPlays.toString(), 'Listens'),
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

  Widget _buildStatisticsSection(BuildContext context, PublicProfileViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Statistics',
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
              '${vm.topSessionPlays} listens',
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

  Widget _buildDefaultAvatar(BuildContext context, String firstName, String lastName) {
    final initial = (firstName.isNotEmpty ? firstName[0] : '') +
        (lastName.isNotEmpty ? lastName[0] : '');
    final displayInitial = initial.isNotEmpty ? initial.toUpperCase() : '?';

    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          displayInitial,
          style: AppTextStyles.h3(context).copyWith(
            color: AppColors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}