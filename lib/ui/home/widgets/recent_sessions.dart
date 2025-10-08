import 'package:flutter/material.dart';
import 'package:agapai/ui/home/view_model/home_view_models.dart';
import 'package:agapai/ui/session/widgets/session_progress_card.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:go_router/go_router.dart';

class RecentSessions extends StatelessWidget {
  const RecentSessions({super.key, required this.items});
  final List<RecentSessionItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            // Add the image
            Image.asset(
              'assets/images/icon_no_data.png',
              height: 80,
              width: 80,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 16),
            // Title
            Text(
              'No recent sessions',
              style: AppTextStyles.titleM(context).copyWith(
                color: AppColors.textDark,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            // Subtitle
            Text(
              'Start learning by scanning or exploring content.',
              style: AppTextStyles.bodyM(context).copyWith(
                color: AppColors.gray,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            // Call to action button
            ElevatedButton.icon(
              onPressed: () => context.push('/scan'),
              icon: const Icon(Icons.document_scanner, size: 20),
              label: const Text('Scan Content'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.only(bottom: 35),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, i) {
        final it = items[i];
        return SessionProgressCard(
          subject: it.subject,
          title: it.title,
          date: it.dateCreated,
          durationSeconds: it.sessionLength,
          rating: it.sessionRating,
          isRatingPercentage: true, // RecentSessionItem now uses 1-100 scale
          donutSize: 60,
          listens: it.listens,
          isBookmarked: i == 0, // Make first item bookmarked for demo
          onBookmarkTap: () {
            // TODO: Handle bookmark toggle
          },
          onTap: () => context.push('/session/${it.id}'),
          uploader: it.uploader,
          isPublic: it.isPublic,
          showPublicBadge: true,
          showMenu: false,
        );
      },
    );
  }
}
