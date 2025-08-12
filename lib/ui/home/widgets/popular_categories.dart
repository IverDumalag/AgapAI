import 'package:flutter/material.dart';
import 'package:agapai/ui/home/view_model/home_view_models.dart';

class PopularCategories extends StatelessWidget {
  const PopularCategories({super.key, required this.items});
  final List<CategoryItem> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final it = items[i];
          return Container(
            width: 140,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(IconData(it.iconCodePoint, fontFamily: 'MaterialIcons'), color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(it.name, style: theme.textTheme.bodyMedium, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
