import 'package:flutter/material.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/core/widgets/skeleton_loaders.dart';

class ExploreTabSkeleton extends StatelessWidget {
  const ExploreTabSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(context),
      body: Semantics(
        label: 'Loading explore page content',
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Bar (static during loading)
              _buildSearchSection(context),

              // Content Sections
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),

                    // Recommended for You Section
                    _buildSectionHeader(context, 'Recommended for You',
                        showViewAll: true),
                    const SizedBox(height: 12),
                    const SizedBox(
                      height: 120,
                      child: SessionsListSkeleton(itemCount: 3),
                    ),
                    const SizedBox(height: 15),

                    // Trending Sessions Section
                    _buildSectionHeader(context, 'Trending Sessions',
                        showViewAll: true),
                    const SizedBox(height: 12),
                    const SizedBox(
                      height: 120,
                      child: SessionsListSkeleton(itemCount: 3),
                    ),
                    const SizedBox(height: 15),

                    // Browse Categories Section
                    _buildSectionHeader(context, 'Browse Categories'),
                    const SizedBox(height: 12),
                    const SizedBox(
                      height: 300,
                      child: CategoriesGridSkeleton(itemCount: 6),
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
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title,
      {bool showViewAll = false}) {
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
        if (showViewAll)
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
    );
  }
}
