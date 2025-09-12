import 'package:flutter/material.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/home/view_model/home_view_models.dart';
import 'package:agapai/ui/home/widgets/recent_sessions.dart';
import 'package:agapai/ui/home/widgets/profile_header.dart';
import 'package:go_router/go_router.dart';

class HomeTabScreen extends StatelessWidget {
  const HomeTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeTabViewModel>();
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 50, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Header with notification
            ProfileHeader(username: 'Samantha'),
            const SizedBox(height: 16),

            // Search Bar with Filter Button
            Row(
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
                        hintText: 'Search here...',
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
                  child: IconButton(
                    onPressed: () {
                      // TODO: Handle filter/sort action
                    },
                    icon: const Icon(
                      Icons.tune,
                      color: Colors.white,
                      size: 20,
                    ),
                    padding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Ready to Learn Banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color.fromARGB(255, 255, 245, 231),
                    const Color.fromARGB(255, 255, 223, 198),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ready to learn something new today?',
                          style: AppTextStyles.titleM(context).copyWith(
                            color: AppColors.textDark,
                            fontWeight: FontWeight.w600,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Explore our interactive sessions to expand your knowledge.',
                          style: AppTextStyles.bodyM(context).copyWith(
                            color: AppColors.textDark,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  
                  Image.asset(
                    'assets/images/image_question.png',
                    width: 120,
                    height: 120,
                    fit: BoxFit.contain,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Browse Categories Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Browse Categories',
                  style: AppTextStyles.titleL(context).copyWith(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w600,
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
            const SizedBox(height: 16),

            // Categories Grid
            _buildCategoriesGrid(),
            const SizedBox(height: 24),

            // Recent Sessions Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Sessions',
                  style: AppTextStyles.titleL(context).copyWith(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w600,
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
            const SizedBox(height: 16),
            RecentSessions(items: vm.recentSessions),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoriesGrid() {
    final categories = [
      CategoryData('Chemistry', Icons.science, const Color(0xFF4285F4), 15),
      CategoryData('Biology', Icons.biotech, const Color(0xFF4CAF50), 12),
      CategoryData('English', Icons.menu_book, const Color(0xFFFF6B35), 8),
      CategoryData('History', Icons.account_balance, const Color(0xFFE91E63), 10),
      CategoryData('Technology', Icons.computer, const Color(0xFF00BCD4), 7),
      CategoryData('Laws', Icons.gavel, const Color(0xFF9C27B0), 11),
    ];

    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          return Padding(
            padding: EdgeInsets.only(right: index == categories.length - 1 ? 0 : 16),
            child: GestureDetector(
              onTap: () {
                final categoryId = category.name.toLowerCase();
                context.push('/home/category/$categoryId?name=${Uri.encodeComponent(category.name)}');
              },
              child: Column(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: category.color,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      category.icon,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: 70,
                    child: Text(
                      category.name,
                      style: AppTextStyles.labelS(context).copyWith(
                        color: AppColors.textDark,
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}


