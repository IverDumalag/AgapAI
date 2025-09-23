import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/leaderboard/view_model/leaderboard_view_model.dart';
import 'package:agapai/domain/models/leaderboard_models.dart';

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
              ? const Center(
                  child: CircularProgressIndicator(),
                )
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
                    child: Text(
                      user.name,
                      style: AppTextStyles.labelS(context).copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 2),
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
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: AppColors.primary.withOpacity(0.1),
      backgroundImage: user.avatarUrl != null && user.avatarUrl!.isNotEmpty
          ? NetworkImage(user.avatarUrl!)
          : null,
      child: user.avatarUrl == null || user.avatarUrl!.isEmpty
          ? Text(
              user.initials,
              style: AppTextStyles.labelM(context).copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: size * 0.3,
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
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        final rank = startingRank + index;

        final bool isEven = index % 2 == 0;
        final Color backgroundColor = isEven
            ? AppColors.gray.withOpacity(0.03)
            : AppColors.gray.withOpacity(0.01);

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: backgroundColor,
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
              SizedBox(
                width: 32,
                child: Text(
                  '$rank',
                  style: AppTextStyles.labelM(context).copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: 16),
              _UserAvatar(user: user, size: 36),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  user.name,
                  style: AppTextStyles.bodyM(context).copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '${user.points}pts',
                style: AppTextStyles.labelM(context).copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
