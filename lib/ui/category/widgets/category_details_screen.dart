import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/category/view_model/category_view_model.dart';
import 'package:agapai/ui/session/widgets/session_progress_card.dart';
import 'package:go_router/go_router.dart';

class CategoryDetailsScreen extends StatelessWidget {
  final String categoryId;
  final String categoryName;

  const CategoryDetailsScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CategoryViewModel(categoryId, categoryName),
      child: const _CategoryDetailsBody(),
    );
  }
}

class _CategoryDetailsBody extends StatelessWidget {
  const _CategoryDetailsBody();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CategoryViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          // Collapsible Header
          SliverAppBar(
            expandedHeight: 280,
            floating: false,
            pinned: true,
            backgroundColor: AppColors.primary,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.bookmark_border, color: Colors.white),
                onPressed: () {
                  // TODO: Handle bookmark
                },
              ),
              IconButton(
                icon: const Icon(Icons.share, color: Colors.white),
                onPressed: () {
                  // TODO: Handle share
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                vm.categoryName,
                style: AppTextStyles.titleM(context).copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary,
                      AppColors.primary.withValues(alpha: 0.8),
                      AppColors.primary.withValues(alpha: 0.4),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.5, 1.0],
                  ),
                ),
                child: Stack(
                  children: [
                    // Decorative squares
                    Positioned(
                      top: 60,
                      right: -20,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: Colors.white.withValues(alpha: 0.05),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 40,
                      left: -30,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                              20), // Square with rounded corners
                          color: Colors.white.withValues(alpha: 0.05),
                        ),
                      ),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            const Spacer(),

                            // Category Icon - Centered
                            Center(
                              child: Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    width: 1,
                                  ),
                                ),
                                child: Icon(
                                  vm.categoryIcon,
                                  size: 64,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Spacer(),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Content Section
          SliverToBoxAdapter(
            child: Container(
              color: Colors.white,
              child: Column(
                children: [
                  // Search and Filter
                  _buildSearchSection(context, vm),

                  // Statistics Cards
                  _buildStatsCards(context, vm),

                  // Available Sessions Header
                  _buildAvailableSessionsHeader(context),
                ],
              ),
            ),
          ),

          // Available Sessions List
          _buildAvailableSessionsList(context, vm),

          const SliverToBoxAdapter(
            child: SizedBox(height: 40),
          ),
        ],
      ),
    );
  }

  Widget _buildAvailableSessionsHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Text(
            'Available Sessions',
            style: AppTextStyles.titleM(context).copyWith(
              color: AppColors.textDark,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchSection(BuildContext context, CategoryViewModel vm) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(5),
              ),
              child: TextField(
                onChanged: vm.setSearchQuery,
                decoration: InputDecoration(
                  hintText: 'Search sessions...',
                  hintStyle: AppTextStyles.bodyM(context).copyWith(
                    color: AppColors.gray,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: AppColors.gray,
                    size: 20,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(5),
            ),
            child: PopupMenuButton<String>(
              icon: Icon(
                Icons.tune,
                color: Colors.white,
                size: 20,
              ),
              onSelected: vm.setSortOption,
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'recent',
                  child: Text('Recent'),
                ),
                const PopupMenuItem(
                  value: 'rating',
                  child: Text('Highest Rating'),
                ),
                const PopupMenuItem(
                  value: 'duration',
                  child: Text('Shortest Duration'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards(BuildContext context, CategoryViewModel vm) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: IntrinsicHeight(
        child: Row(
          children: [
            _buildStatCard(
              context,
              icon: Icons.play_circle_outline,
              value: vm.totalSessions.toString(),
              label: 'Total Sessions',
            ),
            const SizedBox(width: 12),
            _buildStatCard(
              context,
              icon: Icons.people_outline,
              value: vm.formattedActiveLearners,
              label: 'Active Learners',
            ),
            const SizedBox(width: 12),
            _buildStatCard(
              context,
              icon: Icons.trending_up,
              value: vm.averageRating.toStringAsFixed(1),
              label: 'Avg. Rating',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: AppColors.primary,
              size: 24,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: AppTextStyles.titleM(context).copyWith(
                color: AppColors.textDark,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTextStyles.labelS(context).copyWith(
                color: AppColors.gray,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvailableSessionsList(
      BuildContext context, CategoryViewModel vm) {
    if (vm.filteredSessions.isEmpty) {
      return SliverFillRemaining(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 40),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Add the image
                Image.asset(
                  'assets/images/icon_no_data.png',
                  height: 100,
                  width: 100,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 16),
                // Title
                Text(
                  'No sessions found',
                  style: AppTextStyles.titleM(context).copyWith(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                // Subtitle
                Text(
                  'Try adjusting your filters or terms.',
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

    return SliverList.separated(
      itemCount: vm.filteredSessions.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final session = vm.filteredSessions[index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SessionProgressCard(
            subject: session.subject,
            title: session.title,
            date: session.dateCreated,
            durationSeconds: session.sessionLength,
            rating: session.sessionRating,
            isRatingPercentage: false, // RecentSessionItem uses 0-1 scale
            listens: session.listens,
            isBookmarked: false, // TODO: Handle bookmark state
            onBookmarkTap: () {
              // TODO: Handle bookmark toggle
            },
            onTap: () => context.push('/session/${session.id}'),
            uploader: session.uploader,
            showMenu: false,
          ),
        );
      },
    );
  }
}
