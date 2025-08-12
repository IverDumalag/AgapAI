import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:agapai/ui/home/view_model/home_view_models.dart';

class RecentSessions extends StatelessWidget {
  const RecentSessions({super.key, required this.items});
  final List<SessionItem> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final df = DateFormat('MMM d');
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final it = items[i];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceVariant,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                child: Icon(Icons.play_arrow, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(it.title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(it.subtitle, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              Text(df.format(it.date), style: theme.textTheme.labelSmall),
            ],
          ),
        );
      },
    );
  }
}
