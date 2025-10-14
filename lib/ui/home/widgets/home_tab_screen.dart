import 'package:flutter/material.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/home/view_model/home_view_models.dart';
import 'package:agapai/ui/home/widgets/recent_sessions.dart';
import 'package:agapai/ui/home/widgets/profile_header.dart';
import 'package:go_router/go_router.dart';
import 'package:agapai/ui/notifications/view_model/notification_view_model.dart';
import 'package:agapai/ui/core/widgets/skeleton_loaders.dart';

class HomeTabScreen extends StatefulWidget {
  const HomeTabScreen({super.key});

  @override
  State<HomeTabScreen> createState() => _HomeTabScreenState();
}

class _HomeTabScreenState extends State<HomeTabScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<HomeTabViewModel>();
      final notificationVm = context.read<NotificationViewModel>();
      vm.loadUserProfile();
      notificationVm.loadNotifications(); // Load notifications for unread count
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeTabViewModel>();
    final notificationVm = context.watch<NotificationViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 70,
        title: ProfileHeader(
          username: vm.firstName.isNotEmpty ? vm.firstName : vm.username,
          avatarUrl: vm.avatarUrl,
          isLoading: vm.isLoading,
          notificationCount: notificationVm.unreadNotificationCount,
          onNotificationTap: () {
            context.push('/notifications');
          },
        ),
        automaticallyImplyLeading: false,
      ),
      body: RefreshIndicator(
        onRefresh: vm.refresh,
        color: AppColors.primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ready to Learn Banner
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color.fromARGB(255, 255, 245, 231),
                      // keep both gradient variations
                      Color.fromARGB(255, 255, 227, 200),
                      Color.fromARGB(255, 255, 223, 198),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ready to learn something new today?',
                            style: AppTextStyles.titleL(context).copyWith(
                              color: AppColors.textDark,
                              fontWeight: FontWeight.w600,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Expand your knowledge and boost your skills with AgapAI.',
                            style: AppTextStyles.bodyS(context).copyWith(
                              color: AppColors.textDark,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 5),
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
                    style: AppTextStyles.titleM(context).copyWith(
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.go('/explore'),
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
              const SizedBox(height: 16),

              // Recent Sessions Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Sessions',
                    style: AppTextStyles.titleM(context).copyWith(
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.go('/sessions'),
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

              // Recent Sessions Content with Loading State
              (vm.recentSessionsLoading || (vm.recentSessions.isEmpty && vm.isLoading))
                  ? _buildRecentSessionsSkeleton()
                  : RecentSessions(items: vm.recentSessions),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoriesGrid() {
    final vm = context.watch<HomeTabViewModel>();

    if (vm.categoriesLoading) {
      return _buildCategoriesGridSkeleton();
    }

    if (vm.categories.isEmpty) {
      return const SizedBox(
        height: 100,
        child: Center(
          child: Text('No categories available'),
        ),
      );
    }

    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: vm.categories.length,
        itemBuilder: (context, index) {
          final category = vm.categories[index];
          return Padding(
            padding: EdgeInsets.only(
                right: index == vm.categories.length - 1 ? 0 : 16),
            child: GestureDetector(
              onTap: () {
                context.push(
                    '/home/category/${category.id}?name=${Uri.encodeComponent(category.name)}');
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

  Widget _buildCategoriesGridSkeleton() {
    return Semantics(
      label: 'Loading categories',
      excludeSemantics: true,
      child: SizedBox(
        height: 100,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 5,
          itemBuilder: (context, index) {
            return Padding(
              padding: EdgeInsets.only(right: index == 4 ? 0 : 16),
              child: Column(
                children: [
                  SkeletonLoader(
                    width: 56,
                    height: 56,
                    borderRadius: BorderRadius.circular(10),
                    semanticLabel: 'Loading category icon',
                  ),
                  const SizedBox(height: 8),
                  SkeletonLoader(
                    width: 70,
                    height: 12,
                    borderRadius: BorderRadius.circular(4),
                    semanticLabel: 'Loading category name',
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildRecentSessionsSkeleton() {
    return Semantics(
      label: 'Loading recent sessions',
      excludeSemantics: true,
      child: Column(
        children: List.generate(3, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 250, 250, 255),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.gray.withOpacity(0.1),
                  width: 1,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Donut chart skeleton
                    SkeletonLoader(
                      width: 60,
                      height: 60,
                      borderRadius: BorderRadius.circular(30),
                      semanticLabel: 'Loading chart',
                    ),
                    const SizedBox(width: 16),

                    // Content skeleton
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Title
                          SkeletonLoader(
                            width: double.infinity,
                            height: 16,
                            borderRadius: BorderRadius.circular(4),
                            semanticLabel: 'Loading title',
                          ),
                          const SizedBox(height: 4),

                          // Uploader row
                          Row(
                            children: [
                              SkeletonLoader(
                                width: 18,
                                height: 18,
                                borderRadius: BorderRadius.circular(9),
                                semanticLabel: 'Loading avatar',
                              ),
                              const SizedBox(width: 8),
                              SkeletonLoader(
                                width: 100,
                                height: 12,
                                borderRadius: BorderRadius.circular(4),
                                semanticLabel: 'Loading uploader',
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          // Listens and duration row
                          Row(
                            children: [
                              SkeletonLoader(
                                width: 14,
                                height: 14,
                                borderRadius: BorderRadius.circular(2),
                                semanticLabel: 'Loading icon',
                              ),
                              const SizedBox(width: 4),
                              SkeletonLoader(
                                width: 15,
                                height: 12,
                                borderRadius: BorderRadius.circular(4),
                                semanticLabel: 'Loading listens',
                              ),
                              const SizedBox(width: 16),
                              SkeletonLoader(
                                width: 14,
                                height: 14,
                                borderRadius: BorderRadius.circular(2),
                                semanticLabel: 'Loading icon',
                              ),
                              const SizedBox(width: 4),
                              SkeletonLoader(
                                width: 30,
                                height: 12,
                                borderRadius: BorderRadius.circular(4),
                                semanticLabel: 'Loading duration',
                              ),
                              const SizedBox(width: 16),
                              SkeletonLoader(
                                width: 50,
                                height: 16,
                                borderRadius: BorderRadius.circular(8),
                                semanticLabel: 'Loading badge',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
