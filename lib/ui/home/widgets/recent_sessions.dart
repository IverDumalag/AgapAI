import 'package:flutter/material.dart';
import 'package:agapai/ui/home/view_model/home_view_models.dart';
import 'package:agapai/ui/session/widgets/session_progress_card.dart';
import 'package:go_router/go_router.dart';

class RecentSessions extends StatelessWidget {
  const RecentSessions({super.key, required this.items});
  final List<RecentSessionItem> items;

  @override
  Widget build(BuildContext context) {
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
