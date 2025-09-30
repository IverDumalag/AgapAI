import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/session/widgets/session_progress_card.dart';
import 'package:go_router/go_router.dart';
import 'package:agapai/ui/explore/view_model/explore_view_model.dart';
import 'package:agapai/ui/core/widgets/skeleton_loaders.dart';

class ExploreTabScreen extends StatefulWidget {
  const ExploreTabScreen({super.key});

  @override
  State<ExploreTabScreen> createState() => _ExploreTabScreenState();
}

class _ExploreTabScreenState extends State<ExploreTabScreen> {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    // Data initialization will happen in build method after provider is available
  }

  Future<void> _refreshData() async {
    final vm = context.read<ExploreViewModel>();
    await vm.refreshData();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ExploreViewModel>();

    // Initialize data only once after the provider is available
    if (!_initialized) {
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        vm.initializeData();
      });
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(context),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Bar
              _buildSearchSection(context),

              // Content Sections
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Recommended for You Section
                    _buildSectionHeader(context, 'Recommended for You',
                        onViewAll: () => context.push('/explore/recommended')),
                    const SizedBox(height: 12),
                    Semantics(
                      label: vm.isInitializing || vm.sessionsLoading
                          ? 'Loading recommended sessions'
                          : 'Recommended sessions list',
                      liveRegion: vm.isInitializing || vm.sessionsLoading,
                      child: _buildRecommendedSessions(context),
                    ),
                    const SizedBox(height: 15),

                    // Trending Sessions Section
                    _buildSectionHeader(context, 'Trending Sessions',
                        onViewAll: () => context.push('/explore/trending')),
                    const SizedBox(height: 12),
                    Semantics(
                      label: vm.isInitializing || vm.sessionsLoading
                          ? 'Loading trending sessions'
                          : 'Trending sessions list',
                      liveRegion: vm.isInitializing || vm.sessionsLoading,
                      child: _buildTrendingSessions(context),
                    ),
                    const SizedBox(height: 15),

                    // Browse Categories Section
                    _buildSectionHeader(context, 'Browse Categories',
                        onViewAll: () {}),
                    const SizedBox(height: 12),
                    Semantics(
                      label: vm.isInitializing || vm.categoriesLoading
                          ? 'Loading categories'
                          : 'Categories grid',
                      liveRegion: vm.isInitializing || vm.categoriesLoading,
                      child: _buildBrowseCategories(context),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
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
            'Explore',
            style: AppTextStyles.titleL(context).copyWith(
              color: AppColors.textDark,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      // Add bottom border
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1.0),
        child: Container(
          color: AppColors.gray.withOpacity(0.1), // Border color
          height: 1.0,
        ),
      ),
    );
  }

  Widget _buildSearchSection(BuildContext context) {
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
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'recent',
                  child: Text('Most Recent'),
                ),
                const PopupMenuItem(
                  value: 'popular',
                  child: Text('Most Popular'),
                ),
                const PopupMenuItem(
                  value: 'rating',
                  child: Text('Highest Rated'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title,
      {VoidCallback? onViewAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppTextStyles.titleM(context).copyWith(
            color: AppColors.textDark,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        TextButton(
          onPressed: onViewAll,
          child: Text(
            'View all',
            style: AppTextStyles.bodyM(context).copyWith(
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendedSessions(BuildContext context) {
    final vm = context.watch<ExploreViewModel>();
    if ((vm.isInitializing || vm.sessionsLoading) && vm.recommendedSessions.isEmpty) {
      return const SessionsListSkeleton(itemCount: 3);
    }

    if (vm.recommendedSessions.isEmpty) {
      return SizedBox(
        height: 120,
        child: Center(
          child: Text(
            'No recommended sessions available',
            style: AppTextStyles.bodyM(context).copyWith(
              color: AppColors.gray,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 120,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: vm.recommendedSessions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final session = vm.recommendedSessions[index];
          return SizedBox(
            width: 280,
            child: SessionProgressCard(
              subject: session.subject,
              title: session.title,
              date: session.dateCreated,
              durationSeconds: session.sessionLength,
              rating: session.sessionRating,

              isRatingPercentage: false, // RecentSessionItem uses 0-1 scale


              listens: session.listens,

              isBookmarked: false,
              onBookmarkTap: () {},
              onTap: () => context.push('/session/${session.id}'),
              uploader: session.uploader,
              showPublicBadge: false,
              showMenu: false,
            ),
          );
        },
      ),
    );
  }

  Widget _buildTrendingSessions(BuildContext context) {
    final vm = context.watch<ExploreViewModel>();
    if ((vm.isInitializing || vm.sessionsLoading) && vm.trendingSessions.isEmpty) {
      return const SessionsListSkeleton(itemCount: 3);
    }

    if (vm.trendingSessions.isEmpty) {
      return SizedBox(
        height: 120,
        child: Center(
          child: Text(
            'No trending sessions available',
            style: AppTextStyles.bodyM(context).copyWith(
              color: AppColors.gray,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 120,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: vm.trendingSessions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final session = vm.trendingSessions[index];
          return SizedBox(
            width: 280,
            child: SessionProgressCard(
              subject: session.subject,
              title: session.title,
              date: session.dateCreated,
              durationSeconds: session.sessionLength,
              rating: session.sessionRating,
              isRatingPercentage: false, // RecentSessionItem uses 0-1 scale
              listens: session.listens,
              isBookmarked: false,
              onBookmarkTap: () {},
              onTap: () => context.push('/session/${session.id}'),
              uploader: session.uploader,
              showPublicBadge: false,
              showMenu: false,
            ),
          );
        },
      ),
    );
  }

  Widget _buildBrowseCategories(BuildContext context) {
    final vm = context.watch<ExploreViewModel>();
    if ((vm.isInitializing || vm.categoriesLoading) && vm.categories.isEmpty) {
      return SizedBox(
        height: 300, // Fixed height to prevent overflow
        child: CategoriesGridSkeleton(itemCount: 6),
      );
    }

    if (vm.categories.isEmpty) {
      return SizedBox(
        height: 200,
        child: Center(
          child: Text(
            'No categories available',
            style: AppTextStyles.bodyM(context).copyWith(
              color: AppColors.gray,
            ),
          ),
        ),
      );
    }

    final screenWidth = MediaQuery.of(context).size.width;

    final isSmallScreen = screenWidth < 360;
    final isMediumScreen = screenWidth >= 360 && screenWidth < 600;

    double aspectRatio;
    double cardPadding;
    double iconSize;
    double titleFontSize;
    double subtitleFontSize;

    if (isSmallScreen) {
      aspectRatio = 1.1;
      cardPadding = 12;
      iconSize = 22;
      titleFontSize = 12;
      subtitleFontSize = 10;
    } else if (isMediumScreen) {
      aspectRatio = 1.25;
      cardPadding = 14;
      iconSize = 24;
      titleFontSize = 13;
      subtitleFontSize = 10;
    } else {
      aspectRatio = 1.4;
      cardPadding = 16;
      iconSize = 26;
      titleFontSize = 14;
      subtitleFontSize = 11;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: aspectRatio,
          ),
          itemCount: vm.categories.length,
          itemBuilder: (context, index) {
            final category = vm.categories[index];
            return GestureDetector(
              onTap: () {
                final categoryId = category.name.toLowerCase();
                context.push(
                    '/home/category/$categoryId?name=${Uri.encodeComponent(category.name)}');
              },
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _getCategoryColor(category.name)[0],
                      _getCategoryColor(category.name)[1],
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color:
                          _getCategoryColor(category.name)[0].withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Larger geometric pattern in lower right
                    Positioned(
                      bottom: -15,
                      right: -15,
                      child: Transform.rotate(
                        angle: 0.5, // 30 degrees rotation
                        child: Container(
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.white.withOpacity(0.1),
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                top: 10,
                                left: 10,
                                child: Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5),
                                    color: Colors.white.withOpacity(0.2),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 10,
                                right: 10,
                                child: Container(
                                  width: 15,
                                  height: 15,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(3),
                                    color: Colors.white.withOpacity(0.2),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Content
                    Padding(
                      padding: EdgeInsets.all(cardPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(
                            _getCategoryIcon(category.name),
                            color: Colors.white,
                            size: iconSize,
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  category.name,
                                  style: AppTextStyles.titleM(context).copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: titleFontSize,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(height: isSmallScreen ? 1 : 2),
                                Text(
                                  '${category.sessionCount} sessions',
                                  style: AppTextStyles.bodyS(context).copyWith(
                                    color: Colors.white.withOpacity(0.85),
                                    fontSize: subtitleFontSize,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  List<Color> _getCategoryColor(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'chemistry':
        return [
          const Color.fromARGB(255, 113, 168, 255),
          const Color(0xFF4285F4)
        ];
      case 'biology':
        return [
          const Color.fromARGB(255, 118, 222, 123),
          const Color(0xFF4CAF50)
        ];
      case 'english':
        return [
          const Color.fromARGB(255, 255, 144, 103),
          const Color(0xFFFF6B35)
        ];
      case 'history':
        return [
          const Color.fromARGB(255, 255, 73, 134),
          const Color(0xFFE91E63)
        ];
      case 'technology':
        return [
          const Color(0xFF00BCD4),
          const Color.fromARGB(255, 0, 164, 185)
        ];
      case 'laws':
        return [
          const Color.fromARGB(255, 195, 55, 219),
          const Color(0xFF9C27B0)
        ];
      default:
        return [const Color(0xFF42A5F5), const Color(0xFF2196F3)];
    }
  }

  IconData _getCategoryIcon(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'chemistry':
        return Icons.science_rounded;
      case 'biology':
        return Icons.biotech_rounded;
      case 'english':
        return Icons.menu_book_rounded;
      case 'history':
        return Icons.history_edu_rounded;
      case 'technology':
        return Icons.computer_rounded;
      case 'laws':
        return Icons.gavel_rounded;
      default:
        return Icons.book_rounded;
    }
  }
}
