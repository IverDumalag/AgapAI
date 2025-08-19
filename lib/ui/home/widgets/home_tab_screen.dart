import 'package:flutter/material.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/home/view_model/home_view_models.dart';
import 'package:agapai/ui/home/widgets/popular_categories.dart';
import 'package:agapai/ui/home/widgets/recent_sessions.dart';
import 'package:agapai/ui/home/widgets/profile_header.dart';
import 'package:agapai/ui/home/widgets/streak_card.dart';

class HomeTabScreen extends StatelessWidget {
  const HomeTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeTabViewModel>();
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(35, 50, 35, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileHeader(username: 'Username'),
            const SizedBox(height: 25),

            StreakCard(streakDays: vm.streakDays, points: vm.points),
            const SizedBox(height: 25),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Discover Category',
                  style: AppTextStyles.titleL(context).copyWith(
                    color: AppColors.textDark,
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: Text(
                    'View all',
                    style: AppTextStyles.bodyM(context).copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            PopularCategories(items: vm.categories),
            const SizedBox(height: 25),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Sessions',
                  style: AppTextStyles.titleL(context).copyWith(
                    color: AppColors.textDark,
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: Text(
                    'View all',
                    style: AppTextStyles.bodyM(context).copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            RecentSessions(items: vm.recentSessions),
          ],
        ),
      ),
    );
  }
}
