import 'package:agapai/ui/session/view_model/session_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/session/widgets/session_progress_card.dart';
import 'package:go_router/go_router.dart';

class SessionsTabScreen extends StatelessWidget {
  const SessionsTabScreen({super.key});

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
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(vm.activeSubject!, style: AppTextStyles.labelM(context).copyWith(color: AppColors.primary)),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: () => FocusScope.of(context).unfocus(),
                      child: sessions.isEmpty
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
                                    style: AppTextStyles.titleM(context).copyWith(
                                      color: AppColors.textDark,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  // Subtitle
                                  Text(
                                    'Try adjusting your filters or terms.',
                                    style: AppTextStyles.bodyM(context).copyWith(
                                      color: AppColors.gray,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            )
                          : ListView.separated(
                              padding: EdgeInsets.only(bottom: 35),
                              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                              itemCount: sessions.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 12),
                              itemBuilder: (_, i) {
                                final s = sessions[i];
                                return SessionProgressCard(
                                  subject: s.item.subtitle,
                                  title: s.item.title,
                                  date: s.item.date,
                                  durationSeconds: s.sessionLength,
                                  rating: s.sessionRating,
                                  donutSize: 60,
                                  description: s.description,
                                  isBookmarked: i % 3 == 0, // Make every third item bookmarked for demo
                                  onBookmarkTap: () {
                                    // TODO: Handle bookmark toggle
                                  },
                                  onTap: () => context.push('/session/${s.item.id}'),
                                );
                              },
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
          const SizedBox(width: 12), // Space between logo and text
          Text(
            'Sessions',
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
                borderRadius: BorderRadius.circular(24),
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
                  value: 'accuracy',
                  child: Text('Best Accuracy'),
                ),
              ],
              onSelected: (value) {
                // Handle filter selection
                switch (value) {
                  case 'recent':
                    // Sort by most recent
                    break;
                  case 'popular':
                    // Sort by most popular
                    break;
                  case 'accuracy':
                    // Sort by best accuracy
                    break;
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}