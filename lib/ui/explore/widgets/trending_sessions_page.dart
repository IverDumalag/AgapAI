import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/home/view_model/home_view_models.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:go_router/go_router.dart';
import 'package:agapai/ui/core/widgets/skeleton_loaders.dart';
import 'package:agapai/data/services/profile_services.dart';

class TrendingSessionsPage extends StatefulWidget {
  const TrendingSessionsPage({super.key});

  @override
  State<TrendingSessionsPage> createState() => _TrendingSessionsPageState();
}

class _TrendingSessionsPageState extends State<TrendingSessionsPage> {
  final ScrollController _scrollController = ScrollController();
  List<dynamic>? _cachedSortedSessions;
  int _lastSessionsHash = 0;
  bool _isRefreshing = false;
  bool _hasLoadedData = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<ExploreTabViewModel>();
      vm.loadPublicSessions(); // Load full list
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  List<dynamic> _getSortedSessions(List<dynamic> sessions) {
    // Create a simple hash to check if sessions changed
    final currentHash = sessions.length;
    if (_cachedSortedSessions != null && _lastSessionsHash == currentHash) {
      return _cachedSortedSessions!;
    }

    // Sort sessions by listens (descending) for proper ranking
    final sortedSessions = List<dynamic>.from(sessions)
      ..sort((a, b) {
        final aListens = a.listens ?? 0;
        final bListens = b.listens ?? 0;
        if (aListens != bListens) {
          return bListens.compareTo(aListens); // Higher listens first
        }
        // Secondary sort by rating if listens are equal
        final aRating = a.sessionRating ?? 0.0;
        final bRating = b.sessionRating ?? 0.0;
        return bRating.compareTo(aRating);
      });

    _cachedSortedSessions = sortedSessions;
    _lastSessionsHash = currentHash;
    return sortedSessions;
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ExploreTabViewModel>();
    final sortedSessions = _getSortedSessions(vm.trendingSessions);

    // Update hasLoadedData flag when we have data
    if (!_hasLoadedData && sortedSessions.isNotEmpty) {
      _hasLoadedData = true;
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: RefreshIndicator(
        onRefresh: () async {
          // Clear cache to force re-sorting after refresh
          _cachedSortedSessions = null;
          _lastSessionsHash = 0;
          setState(() => _isRefreshing = true);
          try {
            final vm = context.read<ExploreTabViewModel>();
            await vm.loadPublicSessions();
          } finally {
            setState(() => _isRefreshing = false);
          }
        },
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            // Custom App Bar with Hero Header
            _buildSliverAppBar(context),

            SliverPadding(
              padding: const EdgeInsets.only(top: 8),
              sliver: _isRefreshing || (vm.sessionsLoading && !_hasLoadedData)
                  ? TrendingListSkeleton(itemCount: 10)
                  : SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          if (index >= sortedSessions.length) {
                            return const SizedBox(
                              height: 80,
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }

                          final session = sortedSessions[index];
                          final position = index + 1;
                          final changeIndicator = _getChangeIndicator(position);

                          return _buildChartItem(
                            context: context,
                            position: position,
                            session: session,
                            changeIndicator: changeIndicator,
                          );
                        },
                        childCount: vm.sessionsLoading && !_isRefreshing
                            ? sortedSessions.length + 1
                            : sortedSessions.length,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      backgroundColor: AppColors.primary,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => context.pop(),
        tooltip: 'Go back',
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primary,
                AppColors.primary.withOpacity(0.8),
              ],
            ),
          ),
          child: Stack(
            children: [
              // Background pattern
              Positioned(
                right: -50,
                top: -50,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.05),
                  ),
                ),
              ),
              Positioned(
                left: -30,
                bottom: -30,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.05),
                  ),
                ),
              ),
              // Content
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 80, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.trending_up,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Trending',
                          style: AppTextStyles.h4(context).copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Top 50 Sessions',
                      style: AppTextStyles.bodyL(context).copyWith(
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Updated hourly',
                      style: AppTextStyles.bodyS(context).copyWith(
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChartItem({
    required BuildContext context,
    required int position,
    required dynamic session,
    required _ChangeIndicator changeIndicator,
  }) {
    // Format duration from seconds to MM:SS for stats
    final duration = Duration(seconds: session.sessionLength ?? 0);
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60);
    final durationText = '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

    return InkWell(
      onTap: () => context.push('/session/${session.id}'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            bottom: BorderSide(
              color: AppColors.lightgray,
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Position display with arrow below
            SizedBox(
              width: 45,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    position.toString(),
                    style: AppTextStyles.titleM(context).copyWith(
                      color: _getRankColor(position),
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 2),
                  // Change indicator below position
                  SizedBox(
                    width: 20,
                    height: 16,
                    child: Icon(
                      changeIndicator.icon,
                      size: 14,
                      color: changeIndicator.color,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Session thumbnail - simplified
            SizedBox(
              width: 56,
              height: 56,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Icon(
                    Icons.play_circle_outline,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Session details - Expanded to take remaining space
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      session.title,
                      style: AppTextStyles.titleM(context).copyWith(
                        color: AppColors.textDark,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    // Username - fetch actual username from user data
                    _UsernameDisplay(userId: session.userId),
                    const SizedBox(height: 2),
                    // Stats below uploader name
                    Row(
                      children: [
                        Icon(
                          Icons.headphones,
                          size: 12,
                          color: AppColors.gray,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatListens(session.listens),
                          style: AppTextStyles.bodyS(context).copyWith(
                            color: AppColors.gray,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          Icons.access_time,
                          size: 12,
                          color: AppColors.gray,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          durationText,
                          style: AppTextStyles.bodyS(context).copyWith(
                            color: AppColors.gray,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),

            // More options - smaller
            SizedBox(
              width: 32,
              height: 56,
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: Icon(
                  Icons.more_vert,
                  color: AppColors.gray,
                  size: 18,
                ),
                onPressed: () => _showOptionsBottomSheet(context, session),
                tooltip: 'More options',
              ),
            ),
          ],
        ),
      ),
    );
  }  void _showOptionsBottomSheet(BuildContext context, dynamic session) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.lightgray,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.play_arrow),
              title: Text('Play Now', style: AppTextStyles.bodyL(context)),
              onTap: () {
                context.pop();
                context.push('/session/${session.id}');
              },
            ),
            ListTile(
              leading: const Icon(Icons.share_outlined),
              title: Text('Share Session', style: AppTextStyles.bodyL(context)),
              onTap: () => context.pop(),
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text('View Creator', style: AppTextStyles.bodyL(context)),
              onTap: () {
                context.pop();
                context.push('/creator/${session.userId}');
              },
            ),
          ],
        ),
      ),
    );
  }

  String _formatListens(int listens) {
    if (listens >= 1000000) {
      return '${(listens / 1000000).toStringAsFixed(1)}M';
    } else if (listens >= 1000) {
      return '${(listens / 1000).toStringAsFixed(1)}K';
    }
    return listens.toString();
  }

  Color _getRankColor(int position) {
    // All ranks use the same color for consistency
    return AppColors.textDark; // Dark color for better contrast and accessibility
  }

  _ChangeIndicator _getChangeIndicator(int position) {
    // Simulate change indicators - in real app, this would come from data
    if (position <= 5) {
      return _ChangeIndicator(
        icon: Icons.arrow_upward,
        color: Colors.green,
        value: '+${(position * 2)}',
      );
    } else if (position <= 10) {
      return _ChangeIndicator(
        icon: Icons.remove,
        color: AppColors.gray,
        value: null,
      );
    } else {
      return _ChangeIndicator(
        icon: Icons.arrow_downward,
        color: Colors.red,
        value: '-${position - 10}',
      );
    }
  }
}

class _ChangeIndicator {
  final IconData icon;
  final Color color;
  final String? value;

  _ChangeIndicator({
    required this.icon,
    required this.color,
    this.value,
  });
}

class _UsernameDisplay extends StatelessWidget {
  final String userId;

  const _UsernameDisplay({required this.userId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: ProfileService().getPublicProfile(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          // Loading state
          return SizedBox(
            height: 12,
            width: 80,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.lightgray.withOpacity(0.3),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          );
        } else if (snapshot.hasError || snapshot.data == null) {
          // Error state - show fallback
          return Text(
            'Unknown User',
            style: AppTextStyles.bodyS(context).copyWith(
              color: AppColors.gray,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          );
        } else {
          // Success state - show actual username
          final profile = snapshot.data!;
          final firstName = profile['first_name'] ?? '';
          final lastName = profile['last_name'] ?? '';
          final username = profile['username'] ?? '';

          // Prefer full name, fallback to username
          final displayName = (firstName.isNotEmpty && lastName.isNotEmpty)
              ? '$firstName $lastName'
              : username;

          return Text(
            displayName.isNotEmpty ? displayName : 'Unknown User',
            style: AppTextStyles.bodyS(context).copyWith(
              color: AppColors.gray,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          );
        }
      },
    );
  }
}