import 'package:agapai/ui/session/view_model/session_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/session/widgets/session_progress_card.dart';
import 'package:agapai/ui/session/widgets/bin_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:agapai/ui/core/widgets/skeleton_loaders.dart';

class SessionsTabScreen extends StatefulWidget {
  const SessionsTabScreen({super.key});

  @override
  State<SessionsTabScreen> createState() => _SessionsTabScreenState();
}

class _SessionsTabScreenState extends State<SessionsTabScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<SessionsTabViewModel>();
      vm.loadCategories();
      vm.loadSessions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SessionsTabViewModel>();
    final sessions = vm.sessions;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          // Search Section
          _buildSearchSection(context, vm),

          // Category Filter Tabs
          _buildCategoryTabs(context, vm),

          // Sessions List
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  if (vm.activeSubject != null) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: () => vm.toggleSubject(null),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(vm.activeSubject!,
                              style: AppTextStyles.labelM(context)
                                  .copyWith(color: AppColors.primary)),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: () => FocusScope.of(context).unfocus(),
                      child: vm.sessionsLoading && sessions.isEmpty
                          ? _buildLoadingSkeleton()
                          : sessions.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // Add the image
                                      Image.asset(
                                        'assets/images/icon_no_data.png',
                                        height: 100,
                                        width: 100,
                                        fit: BoxFit.contain,
                                      ),
                                      const SizedBox(height: 16),
                                      // Title
                                      Text(
                                        'No sessions found',
                                        style: AppTextStyles.titleM(context)
                                            .copyWith(
                                          color: AppColors.textDark,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      // Subtitle
                                      Text(
                                        'Try adjusting your filters or terms.',
                                        style: AppTextStyles.bodyM(context)
                                            .copyWith(
                                          color: AppColors.gray,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                )
                              : RefreshIndicator(
                                  onRefresh: vm.refresh,
                                  color: AppColors.primary,
                                  child: ListView.separated(
                                    padding: EdgeInsets.only(bottom: 35),
                                    keyboardDismissBehavior:
                                        ScrollViewKeyboardDismissBehavior
                                            .onDrag,
                                    itemCount: sessions.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 16),
                                    itemBuilder: (_, i) {
                                      final s = sessions[i];
                                      return SessionProgressCard(
                                        subject: s.item.subtitle,
                                        title: s.item.title,
                                        date: s.item.date,
                                        durationSeconds: s.sessionLength,
                                        rating: s.sessionRating,
                                        isRatingPercentage:
                                            s.isRatingPercentage,
                                        donutSize: 60,
                                        listens: s.listens,
                                        isBookmarked: i % 3 == 0,
                                        onBookmarkTap: () {
                                          // TODO: Handle bookmark toggle
                                        },
                                        onTap: () =>
                                            context.push('/session/${s.item.id}'),
                                        uploader: s.uploader,
                                        onEdit: () => _editSession(context, s),
                                        onDelete: () =>
                                            _deleteSession(context, vm, s),
                                        isPublic: s.isPublic,
                                        showMenu: true,
                                      );
                                    },
                                  ),
                                ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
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
          const SizedBox(width: 12),
          Text(
            'Sessions',
            style: AppTextStyles.titleL(context).copyWith(
              color: AppColors.textDark,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      actions: [
        Consumer<SessionsTabViewModel>(
          builder: (context, vm, child) => _buildBinButton(context, vm),
        ),
        const SizedBox(width: 16),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1.0),
        child: Container(
          color: AppColors.gray.withOpacity(0.1),
          height: 1.0,
        ),
      ),
    );
  }

  Widget _buildSearchSection(BuildContext context, SessionsTabViewModel vm) {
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
                onChanged: vm.setQuery,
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
                  value: 'accuracy',
                  child: Text('Best Accuracy'),
                ),
              ],
              onSelected: (value) {
                switch (value) {
                  case 'recent':
                    vm.setSortOption(SessionSortOption.recent);
                    break;
                  case 'popular':
                    vm.setSortOption(SessionSortOption.popular);
                    break;
                  case 'accuracy':
                    vm.setSortOption(SessionSortOption.accuracy);
                    break;
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs(BuildContext context, SessionsTabViewModel vm) {
    if (vm.categoriesLoading) {
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        height: 40,
        child: const Center(
            child: SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        )),
      );
    }

    final categories = vm.categoryNames;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: SizedBox(
        height: 40,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final category = categories[index];
            final isSelected =
                (category == 'All' && vm.selectedCategory == null) ||
                    vm.selectedCategory == category;

            return Container(
              margin: EdgeInsets.only(
                  right: index < categories.length - 1 ? 12 : 0),
              child: GestureDetector(
                onTap: () =>
                    vm.setSelectedCategory(category == 'All' ? null : category),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
                    category,
                    style: AppTextStyles.labelM(context).copyWith(
                      color: isSelected ? Colors.white : AppColors.gray,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _editSession(BuildContext context, SessionDisplay session) async {
    final result =
        await context.push('/session-management/edit/${session.item.id}');

    // If the session was successfully updated, refresh the sessions list
    if (result == true && mounted) {
      final vm = context.read<SessionsTabViewModel>();
      vm.loadSessions();
    }
  }

  void _deleteSession(
      BuildContext context, SessionsTabViewModel vm, SessionDisplay session) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Archive Session'),
        content: Text(
            'Are you sure you want to archive "${session.item.title}"? You can undo this action before exiting the app.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final success =
                  await vm.deleteSession(int.parse(session.item.id));
              if (!success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to archive session'),
                    backgroundColor: Colors.red,
                  ),
                );
              } else if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                        'Session archived! You can view or permanently delete it by clicking the bin icon in the top right.'),
                    backgroundColor: Colors.orange,
                    duration: Duration(seconds: 5),
                  ),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Archive'),
          ),
        ],
      ),
    );
  }

  Widget _buildBinButton(BuildContext context, SessionsTabViewModel vm) {
    final archivedCount = vm.archivedSessionsCount;

    return Stack(
      children: [
        IconButton(
          onPressed: () => _navigateToBinScreen(context),
          icon: Icon(
            Icons.delete_outline,
            color: AppColors.textDark,
            size: 24,
          ),
        ),
        if (archivedCount > 0)
          Positioned(
            right: 4,
            top: 4,
            child: Container(
              constraints: BoxConstraints(minWidth: 18),
              height: 18,
              padding: EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(9),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  archivedCount > 99 ? '99+' : archivedCount.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _navigateToBinScreen(BuildContext context) {
    final vm = context.read<SessionsTabViewModel>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChangeNotifierProvider.value(
          value: vm,
          child: const BinScreen(),
        ),
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return Semantics(
      label: 'Loading sessions',
      excludeSemantics: true,
      child: ListView.separated(
        padding: const EdgeInsets.only(bottom: 35),
        itemCount: 5,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (_, index) => _buildSessionCardSkeleton(),
      ),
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
    );
  }
}
