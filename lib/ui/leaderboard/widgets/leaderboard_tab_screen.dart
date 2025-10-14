import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/leaderboard/view_model/leaderboard_view_model.dart';
import 'package:agapai/domain/models/leaderboard_models.dart';
import 'package:agapai/ui/core/widgets/skeleton_loaders.dart';

class LeaderboardTabScreen extends StatelessWidget {
  const LeaderboardTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LeaderboardViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            title: Row(
              children: [
                Image.asset(
                  'assets/images/logo_AgapAI.png',
                  height: 26,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 12),
                Text(
                  'Leaderboard',
                  style: AppTextStyles.titleL(context).copyWith(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
              ],
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1.0),
              child: Container(
                color: AppColors.gray.withOpacity(0.1),
                height: 1.0,
              ),
            ),
          ),
          body: viewModel.isLoading
              ? _buildLeaderboardSkeleton(context)
              : viewModel.errorMessage != null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 64,
                            color: AppColors.gray,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Error loading leaderboard',
                            style: AppTextStyles.titleM(context).copyWith(
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            viewModel.errorMessage!,
                            style: AppTextStyles.bodyS(context).copyWith(
                              color: AppColors.gray,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: viewModel.refreshLeaderboard,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    )
                  : viewModel.leaderboardData.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.leaderboard_outlined,
                                size: 64,
                                color: AppColors.gray,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No leaderboard data',
                                style: AppTextStyles.titleM(context).copyWith(
                                  color: AppColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Be the first to earn points!',
                                style: AppTextStyles.bodyS(context).copyWith(
                                  color: AppColors.gray,
                                ),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16.0),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: _PeriodSelector(viewModel: viewModel),
                            ),
                            Container(
                              color: Colors.white,
                              child: _PodiumSection(
                                topThree: viewModel.topThree,
                              ),
                            ),
                            Expanded(
                              child: Container(
                                color: Colors.white,
                                child: _UsersList(
                                  users: viewModel.remainingUsers,
                                  startingRank: 4,
                                ),
                              ),
                            ),
                          ],
                        ),
        );
      },
    );
  }

  Widget _buildLeaderboardSkeleton(BuildContext context) {
    return Column(
      children: [
        // Period Selector Skeleton
        Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: List.generate(3, (index) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index < 2 ? 12 : 0,
                  ),
                  child: SkeletonLoader(
                    width: double.infinity,
                    height: 40,
                    borderRadius: BorderRadius.circular(20),
                    semanticLabel: 'Loading period tab',
                  ),
                ),
              );
            }),
          ),
        ),

        // Podium Skeleton
        Container(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              children: [
                // Top 3 avatars and names
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(3, (index) {
                    final sizes = [40.0, 50.0, 40.0];
                    return Column(
                      children: [
                        SkeletonLoader(
                          width: sizes[index],
                          height: sizes[index],
                          borderRadius: BorderRadius.circular(sizes[index] / 2),
                          semanticLabel: 'Loading avatar',
                        ),
                        const SizedBox(height: 8),
                        SkeletonLoader(
                          width: 80,
                          height: 14,
                          borderRadius: BorderRadius.circular(4),
                          semanticLabel: 'Loading name',
                        ),
                        const SizedBox(height: 4),
                        SkeletonLoader(
                          width: 50,
                          height: 12,
                          borderRadius: BorderRadius.circular(4),
                          semanticLabel: 'Loading points',
                        ),
                        const SizedBox(height: 8),
                      ],
                    );
                  }),
                ),
                // Podium blocks
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SkeletonLoader(
                      width: 80,
                      height: 80,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(8),
                        topRight: Radius.circular(8),
                      ),
                      semanticLabel: 'Loading podium',
                    ),
                    SkeletonLoader(
                      width: 80,
                      height: 100,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(8),
                        topRight: Radius.circular(8),
                      ),
                      semanticLabel: 'Loading podium',
                    ),
                    SkeletonLoader(
                      width: 80,
                      height: 60,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(8),
                        topRight: Radius.circular(8),
                      ),
                      semanticLabel: 'Loading podium',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Users List Skeleton
        Expanded(
          child: Container(
            color: Colors.white,
            child: Semantics(
              label: 'Loading leaderboard users',
              excludeSemantics: true,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: 7,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: index % 2 == 0
                          ? AppColors.gray.withOpacity(0.03)
                          : AppColors.gray.withOpacity(0.01),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 2,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        SkeletonLoader(
                          width: 32,
                          height: 16,
                          borderRadius: BorderRadius.circular(4),
                          semanticLabel: 'Loading rank',
                        ),
                        const SizedBox(width: 16),
                        SkeletonLoader(
                          width: 36,
                          height: 36,
                          borderRadius: BorderRadius.circular(18),
                          semanticLabel: 'Loading avatar',
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: SkeletonLoader(
                            width: double.infinity,
                            height: 16,
                            borderRadius: BorderRadius.circular(4),
                            semanticLabel: 'Loading name',
                          ),
                        ),
                        const SizedBox(width: 16),
                        SkeletonLoader(
                          width: 50,
                          height: 16,
                          borderRadius: BorderRadius.circular(4),
                          semanticLabel: 'Loading points',
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PeriodSelector extends StatelessWidget {
  final LeaderboardViewModel viewModel;

  const _PeriodSelector({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _PeriodTab(
            title: 'Weekly',
            isSelected: viewModel.selectedPeriod == LeaderboardPeriod.weekly,
            onTap: () => viewModel.setPeriod(LeaderboardPeriod.weekly),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _PeriodTab(
            title: 'Monthly',
            isSelected: viewModel.selectedPeriod == LeaderboardPeriod.monthly,
            onTap: () => viewModel.setPeriod(LeaderboardPeriod.monthly),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _PeriodTab(
            title: 'All Time',
            isSelected: viewModel.selectedPeriod == LeaderboardPeriod.allTime,
            onTap: () => viewModel.setPeriod(LeaderboardPeriod.allTime),
          ),
        ),
      ],
    );
  }
}

class _PeriodTab extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _PeriodTab({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : AppColors.gray.withOpacity(0.3),
            width: 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          title,
          style: AppTextStyles.labelM(context).copyWith(
            color: isSelected ? Colors.white : AppColors.gray,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _PodiumSection extends StatelessWidget {
  final List<LeaderboardUser> topThree;

  const _PodiumSection({required this.topThree});

  @override
  Widget build(BuildContext context) {
    if (topThree.isEmpty) return const SizedBox();

    // Handle cases with fewer than 3 users
    final List<LeaderboardUser?> podiumOrder = [
      topThree.length > 1 ? topThree[1] : null, // 2nd place
      topThree[0], // 1st place (always exists)
      topThree.length > 2 ? topThree[2] : null, // 3rd place
    ];

    final List<double> podiumHeights = [80, 100, 60];
    final List<int> podiumNumbers = [2, 1, 3];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(3, (index) {
              final user = podiumOrder[index];
              if (user == null) {
                return SizedBox(
                  width: 80,
                  child: Column(
                    children: [
                      const SizedBox(height: 50), // Space for avatar
                      const SizedBox(height: 8),
                      const SizedBox(height: 16), // Space for name
                      const SizedBox(height: 8),
                      _PodiumBlock(
                        height: podiumHeights[index],
                        number: podiumNumbers[index],
                        isWinner: podiumNumbers[index] == 1,
                        isEmpty: true,
                      ),
                    ],
                  ),
                );
              }

              return Column(
                children: [
                  _UserAvatar(
                    user: user,
                    size: index == 1 ? 50 : 40,
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: 80,
                    child: Column(
                      children: [
                        Text(
                          user.fullName,
                          style: AppTextStyles.labelS(context).copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                            fontSize: 12,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '@${user.username}',
                          style: AppTextStyles.labelS(context).copyWith(
                            color: AppColors.gray,
                            fontSize: 10,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${user.points}pts',
                    style: AppTextStyles.labelS(context).copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              );
            }),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(3, (index) {
              return _PodiumBlock(
                height: podiumHeights[index],
                number: podiumNumbers[index],
                isWinner: podiumNumbers[index] == 1,
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _UserAvatar extends StatelessWidget {
  final LeaderboardUser user;
  final double size;

  const _UserAvatar({
    required this.user,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final hasAvatar = user.avatarUrl != null && user.avatarUrl!.isNotEmpty;
    
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: AppColors.primary.withOpacity(0.1),
      backgroundImage: hasAvatar
          ? NetworkImage(user.avatarUrl!)
          : null,
      onBackgroundImageError: hasAvatar
          ? (exception, stackTrace) {
              // Error loading image, will fall back to initials
            }
          : null,
      child: !hasAvatar
          ? Text(
              user.initials,
              style: AppTextStyles.labelM(context).copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: size * 0.35,
              ),
            )
          : null,
    );
  }
}

class _PodiumBlock extends StatelessWidget {
  final double height;
  final int number;
  final bool isWinner;
  final bool isEmpty;

  const _PodiumBlock({
    required this.height,
    required this.number,
    required this.isWinner,
    this.isEmpty = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      height: height,
      decoration: BoxDecoration(
        gradient: isEmpty
            ? LinearGradient(
                colors: [
                  AppColors.gray.withOpacity(0.3),
                  AppColors.gray.withOpacity(0.1),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              )
            : LinearGradient(
                colors: [
                  AppColors.primary,
                  AppColors.primary.withOpacity(0.7),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
      ),
      child: isEmpty
          ? Center(
              child: Icon(
                Icons.person_outline,
                color: AppColors.gray,
                size: 24,
              ),
            )
          : Center(
              child: Text(
                '$number',
                style: AppTextStyles.h4(context).copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: isWinner ? 32 : 24,
                ),
              ),
            ),
    );
  }
}

class _UsersList extends StatelessWidget {
  final List<LeaderboardUser> users;
  final int startingRank;

  const _UsersList({
    required this.users,
    required this.startingRank,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<LeaderboardViewModel>(
      builder: (context, viewModel, child) {
        final currentUserId = viewModel.currentUserId;
        
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: users.length,
          itemBuilder: (context, index) {
            final user = users[index];
            final rank = startingRank + index;
            final isCurrentUser = currentUserId != null && user.userId == currentUserId;

            return _buildUserCard(context, user, rank, isCurrentUser);
          },
        );
      },
    );
  }

  Widget _buildUserCard(BuildContext context, LeaderboardUser user, int rank, bool isCurrentUser) {
    final bool isTopTen = rank <= 10;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        gradient: isCurrentUser
            ? LinearGradient(
                colors: [
                  AppColors.primary.withOpacity(0.12),
                  AppColors.primary.withOpacity(0.04),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              )
            : null,
        color: isCurrentUser
            ? null
            : (rank % 2 == 0
                ? AppColors.gray.withOpacity(0.03)
                : Colors.white),
        borderRadius: BorderRadius.circular(12),
        border: isCurrentUser
            ? Border.all(
                color: AppColors.primary.withOpacity(0.4),
                width: 2,
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: isCurrentUser
                ? AppColors.primary.withOpacity(0.15)
                : Colors.black.withOpacity(0.04),
            blurRadius: isCurrentUser ? 8 : 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        child: Row(
          children: [
            // Rank column with status indicator below
            _buildRankWithStatus(context, rank, user, isTopTen),
            const SizedBox(width: 14),
            
            // Avatar
            _buildAvatar(user, isCurrentUser, isTopTen),
            const SizedBox(width: 14),
            
            // Name and username
            Expanded(
              child: _buildUserInfo(context, user, isCurrentUser),
            ),
            const SizedBox(width: 12),
            
            // Points badge
            _buildPointsBadge(context, user, isCurrentUser, isTopTen, rank),
          ],
        ),
      ),
    );
  }

  Widget _buildRankWithStatus(BuildContext context, int rank, LeaderboardUser user, bool isTopTen) {
    final rankColor = _getRankColor(rank);
    
    return SizedBox(
      width: 48,
      child: Column(
        children: [
          Text(
            '#$rank',
            style: AppTextStyles.labelM(context).copyWith(
              fontWeight: FontWeight.w700,
              color: rankColor,
              fontSize: isTopTen ? 16 : 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          // Rank change indicator below the rank
          if (user.rankChange != RankChange.same && user.rankChange != RankChange.new_entry)
            _RankChangeIndicator(
              rankChange: user.rankChange,
              difference: user.rankDifference,
            ),
        ],
      ),
    );
  }

  Widget _buildAvatar(LeaderboardUser user, bool isCurrentUser, bool isTopTen) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isCurrentUser
              ? AppColors.primary
              : (isTopTen ? _getRankColor(user.rank).withOpacity(0.3) : Colors.transparent),
          width: isCurrentUser ? 2.5 : 2,
        ),
      ),
      child: _UserAvatar(user: user, size: 48),
    );
  }

  Widget _buildUserInfo(BuildContext context, LeaderboardUser user, bool isCurrentUser) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                user.fullName,
                style: AppTextStyles.bodyM(context).copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                  fontSize: 15,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isCurrentUser) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'YOU',
                  style: AppTextStyles.labelS(context).copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 3),
        Text(
          '@${user.username}',
          style: AppTextStyles.bodyS(context).copyWith(
            color: AppColors.gray,
            fontSize: 13,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildPointsBadge(BuildContext context, LeaderboardUser user, bool isCurrentUser, bool isTopTen, int rank) {
    final rankColor = _getRankColor(rank);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isCurrentUser
            ? AppColors.primary.withOpacity(0.15)
            : (isTopTen
                ? rankColor.withOpacity(0.1)
                : AppColors.gray.withOpacity(0.08)),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCurrentUser
              ? AppColors.primary.withOpacity(0.3)
              : (isTopTen
                  ? rankColor.withOpacity(0.2)
                  : AppColors.gray.withOpacity(0.15)),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.stars,
            size: 12,
            color: isCurrentUser
                ? AppColors.primary
                : (isTopTen ? rankColor : AppColors.gray),
          ),
          const SizedBox(width: 4),
          Text(
            '${user.points}',
            style: AppTextStyles.labelM(context).copyWith(
              color: isCurrentUser
                  ? AppColors.primary
                  : (isTopTen ? rankColor : AppColors.textDark),
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Color _getRankColor(int rank) {
    if (rank <= 3) return Colors.amber.shade700;
    if (rank <= 10) return Colors.blue.shade600;
    if (rank <= 20) return Colors.green.shade600;
    return AppColors.gray;
  }
}

class _RankChangeIndicator extends StatelessWidget {
  final RankChange rankChange;
  final int? difference;

  const _RankChangeIndicator({
    required this.rankChange,
    this.difference,
  });

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color color;
    
    switch (rankChange) {
      case RankChange.up:
        icon = Icons.arrow_upward;
        color = Colors.green;
        break;
      case RankChange.down:
        icon = Icons.arrow_downward;
        color = Colors.red;
        break;
      case RankChange.new_entry:
        icon = Icons.fiber_new;
        color = Colors.blue;
        break;
      case RankChange.same:
        icon = Icons.remove;
        color = Colors.grey;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 10,
          ),
          if (difference != null && difference!.abs() > 0) ...[
            const SizedBox(width: 2),
            Text(
              '${difference!.abs()}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
