import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/home/view_model/home_view_models.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/session/widgets/session_progress_card.dart';
import 'package:go_router/go_router.dart';

class ExploreTabScreen extends StatelessWidget {
  const ExploreTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ExploreTabViewModel>();
    
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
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
                  _buildSectionHeader(context, 'Recommended for You', onViewAll: () {}),
                  const SizedBox(height: 16),
                  _buildRecommendedSessions(context, vm),
                  const SizedBox(height: 20),
                  
                  // Trending Sessions Section
                  _buildSectionHeader(context, 'Trending Sessions', onViewAll: () {}),
                  const SizedBox(height: 16),
                  _buildTrendingSessions(context, vm),
                  const SizedBox(height: 20),
                  
                  // Browse Categories Section
                  _buildSectionHeader(context, 'Browse Categories', onViewAll: () {}),
                  const SizedBox(height: 16),
                  _buildBrowseCategories(context, vm),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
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
                borderRadius: BorderRadius.circular(24),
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
              borderRadius: BorderRadius.circular(12),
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

  Widget _buildSectionHeader(BuildContext context, String title, {VoidCallback? onViewAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppTextStyles.titleL(context).copyWith(
            color: AppColors.textDark,
            fontWeight: FontWeight.w600,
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

  Widget _buildRecommendedSessions(BuildContext context, ExploreTabViewModel vm) {
    return SizedBox(
      height: 240,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: vm.recommendedSessions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final session = vm.recommendedSessions[index];
          return SizedBox(
            width: 300,
            child: SessionProgressCard(
              subject: session.subject,
              title: session.title,
              date: session.dateCreated,
              durationSeconds: session.sessionLength,
              rating: session.sessionRating,
              description: session.description,
              isBookmarked: false,
              onBookmarkTap: () {},
              onTap: () => context.push('/session/${session.id}'),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTrendingSessions(BuildContext context, ExploreTabViewModel vm) {
    return SizedBox(
      height: 240,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: vm.trendingSessions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final session = vm.trendingSessions[index];
          return SizedBox(
            width: 300,
            child: SessionProgressCard(
              subject: session.subject,
              title: session.title,
              date: session.dateCreated,
              durationSeconds: session.sessionLength,
              rating: session.sessionRating,
              description: session.description,
              isBookmarked: false,
              onBookmarkTap: () {},
              onTap: () => context.push('/session/${session.id}'),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBrowseCategories(BuildContext context, ExploreTabViewModel vm) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate number of rows needed
        final itemsPerRow = 2;
        final numberOfRows = (vm.categories.length / itemsPerRow).ceil();
        final cardHeight = 120.0; // Fixed height per card
        final totalHeight = (numberOfRows * cardHeight) + ((numberOfRows - 1) * 16); // Include spacing
        
        return SizedBox(
          height: totalHeight,
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.6, // Adjusted for better proportions
            ),
            itemCount: vm.categories.length,
            itemBuilder: (context, index) {
              final category = vm.categories[index];
              return GestureDetector(
                onTap: () {
                  final categoryId = category.name.toLowerCase();
                  context.push('/home/category/$categoryId?name=${Uri.encodeComponent(category.name)}');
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
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: _getCategoryColor(category.name)[0].withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            _getCategoryIcon(category.name),
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                category.name,
                                style: AppTextStyles.titleM(context).copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${category.sessionCount} sessions',
                                style: AppTextStyles.bodyS(context).copyWith(
                                  color: Colors.white.withOpacity(0.85),
                                  fontSize: 11,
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
                ),
              );
            },
          ),
        );
      },
    );
  }

  List<Color> _getCategoryColor(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'chemistry':
        return [const Color(0xFFF06292), const Color(0xFFE91E63)]; // Pink
      case 'biology':
        return [const Color(0xFF66BB6A), const Color(0xFF4CAF50)]; // Green
      case 'english':
        return [const Color(0xFF42A5F5), const Color(0xFF2196F3)]; // Blue
      case 'history':
        return [const Color(0xFFFFB74D), const Color(0xFFFF9800)]; // Orange
      case 'technology':
        return [const Color(0xFFAB47BC), const Color(0xFF9C27B0)]; // Purple
      case 'laws':
        return [const Color(0xFF26C6DA), const Color(0xFF00BCD4)]; // Cyan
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