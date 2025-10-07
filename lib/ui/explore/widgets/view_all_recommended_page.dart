import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/home/view_model/home_view_models.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:go_router/go_router.dart';
import 'package:agapai/ui/core/widgets/skeleton_loaders.dart';

class ViewAllRecommendedPage extends StatefulWidget {
  const ViewAllRecommendedPage({super.key});

  @override
  State<ViewAllRecommendedPage> createState() => _ViewAllRecommendedPageState();
}

class _ViewAllRecommendedPageState extends State<ViewAllRecommendedPage> {
  @override
  void initState() {
    super.initState();
    // Ensure data is loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<ExploreTabViewModel>();
      if (vm.recommendedSessions.isEmpty) {
        vm.initializeExploreData();
      }
    });
  }

  Future<void> _refreshData() async {
    final vm = context.read<ExploreTabViewModel>();
    await vm.initializeExploreData();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ExploreTabViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => context.pop(),
          tooltip: 'Go back',
        ),
        title: Text(
          'Recommended for You',
          style: AppTextStyles.titleL(context).copyWith(
            color: AppColors.textDark,
            fontWeight: FontWeight.w700,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(
            color: AppColors.gray.withOpacity(0.1),
            height: 1.0,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: vm.isInitializing || vm.sessionsLoading
            ? _buildLoadingView()
            : _buildContentView(context, vm),
      ),
    );
  }

  Widget _buildLoadingView() {
    return GridView.builder(
      padding: const EdgeInsets.all(20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.85, // Increased from 0.8 to 0.85 for better fit
      ),
      itemCount: 6,
      itemBuilder: (context, index) {
        return _buildSessionCardSkeleton();
      },
    );
  }

  Widget _buildSessionCardSkeleton() {
    return Container(
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 250, 250, 255),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.gray.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Image/Icon section skeleton
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(10),
                  topRight: Radius.circular(10),
                ),
              ),
              child: Center(
                child: SkeletonLoader(
                  width: 48,
                  height: 48,
                  borderRadius: BorderRadius.circular(24),
                  semanticLabel: 'Loading session icon',
                ),
              ),
            ),
          ),

          // Content section skeleton - reduced padding and spacing
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(8), // Reduced from 12 to 8
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment:
                    MainAxisAlignment.spaceEvenly, // Changed from spaceBetween
                children: [
                  // Score skeleton
                  Row(
                    children: [
                      SkeletonLoader(
                        width: 16,
                        height: 16,
                        borderRadius: BorderRadius.circular(
                            8), // Rounded for trending icon
                        semanticLabel: 'Loading score icon',
                      ),
                      const SizedBox(width: 4),
                      SkeletonLoader(
                        width: 30,
                        height: 12,
                        borderRadius: BorderRadius.circular(2),
                        semanticLabel: 'Loading score',
                      ),
                    ],
                  ),

                  // Title skeleton - reduced spacing
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonLoader(
                        width: double.infinity,
                        height: 12, // Reduced from 14 to 12
                        borderRadius: BorderRadius.circular(2),
                        semanticLabel: 'Loading title line 1',
                      ),
                      const SizedBox(height: 2), // Reduced from 4 to 2
                      SkeletonLoader(
                        width: 100, // Reduced width
                        height: 12, // Reduced from 14 to 12
                        borderRadius: BorderRadius.circular(2),
                        semanticLabel: 'Loading title line 2',
                      ),
                    ],
                  ),

                  // Duration skeleton
                  Row(
                    children: [
                      SkeletonLoader(
                        width: 14,
                        height: 14,
                        borderRadius: BorderRadius.circular(2),
                        semanticLabel: 'Loading duration icon',
                      ),
                      const SizedBox(width: 4),
                      SkeletonLoader(
                        width: 35, // Reduced width
                        height: 12,
                        borderRadius: BorderRadius.circular(2),
                        semanticLabel: 'Loading duration',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentView(BuildContext context, ExploreTabViewModel vm) {
    if (vm.recommendedSessions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.recommend_outlined,
              size: 64,
              color: AppColors.gray.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No recommended sessions available',
              style: AppTextStyles.bodyL(context).copyWith(
                color: AppColors.gray,
              ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.85, // Increased from 0.8 to 0.85 for better fit
      ),
      itemCount: vm.recommendedSessions.length,
      itemBuilder: (context, index) {
        final session = vm.recommendedSessions[index];
        return _buildSessionCard(context, session);
      },
    );
  }

  Widget _buildSessionCard(BuildContext context, dynamic session) {
    // Format duration
    final duration = Duration(seconds: session.sessionLength);
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    final durationText =
        minutes > 0 ? '${minutes}m ${seconds}s' : '${seconds}s';

    // Get category icon
    final categoryIcon = _getCategoryIcon(session.subject);

    return GestureDetector(
      onTap: () => context.push('/session/${session.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 250, 250, 255),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AppColors.gray.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image/Icon section
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: _getCategoryColor(session.subject).withOpacity(0.1),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(10),
                    topRight: Radius.circular(10),
                  ),
                ),
                child: Icon(
                  categoryIcon,
                  size: 48,
                  color: _getCategoryColor(session.subject),
                ),
              ),
            ),

            // Content section - adjusted for better fit
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8), // Reduced from 12 to 8
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment
                      .spaceEvenly, // Changed from spaceBetween
                  children: [
                    // Session Score with trending up icon
                    Row(
                      children: [
                        Icon(
                          Icons
                              .trending_up_rounded, // More professional than assessment
                          size: 16,
                          color: _getScoreColor(session.sessionRating),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${session.sessionRating.round()}%',
                          style: AppTextStyles.bodyS(context).copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),

                    // Session title - simplified responsive logic
                    Flexible(
                      child: Text(
                        session.title,
                        style: AppTextStyles.bodyM(context).copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    // Duration
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color: AppColors.gray,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          durationText,
                          style: AppTextStyles.bodyS(context).copyWith(
                            color: AppColors.gray,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String subject) {
    final subjectLower = subject.toLowerCase();
    switch (subjectLower) {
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
      case 'physics':
        return Icons.auto_awesome;
      case 'mathematics':
        return Icons.calculate;
      case 'literature':
        return Icons.library_books;
      case 'geography':
        return Icons.public;
      default:
        return Icons.school_rounded;
    }
  }

  Color _getCategoryColor(String subject) {
    final subjectLower = subject.toLowerCase();
    switch (subjectLower) {
      case 'chemistry':
        return const Color(0xFF4285F4);
      case 'biology':
        return const Color(0xFF4CAF50);
      case 'english':
        return const Color(0xFFFF6B35);
      case 'history':
        return const Color(0xFFE91E63);
      case 'technology':
        return const Color(0xFF00BCD4);
      case 'laws':
        return const Color(0xFF9C27B0);
      case 'physics':
        return const Color(0xFF2196F3);
      case 'mathematics':
        return const Color(0xFF3F51B5);
      case 'literature':
        return const Color(0xFF795548);
      case 'geography':
        return const Color(0xFF607D8B);
      default:
        return AppColors.primary;
    }
  }

  Color _getScoreColor(double score) {
    // Score is now 1-100 scale, so adjust thresholds accordingly
    if (score >= 80) return const Color(0xFF4CAF50); // Green
    if (score >= 60) return const Color(0xFFFF9800); // Orange
    return const Color(0xFFF44336); // Red
  }
}
