import 'package:flutter/material.dart';
import 'package:agapai/ui/home/view_model/home_view_models.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';

class PopularCategories extends StatelessWidget {
  const PopularCategories({super.key, required this.items});
  final List<CategoryItem> items;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final it = items[i];

          // Create a neon-like variant by boosting saturation & adjusting lightness.
      final hsl = HSLColor.fromColor(it.cardColor);
      // Darker neon: keep saturation high, only slightly raise lightness for base, modest highlight.
      final neonHsl = hsl
        .withSaturation((hsl.saturation * 1.45).clamp(0.0, 1.0))
        .withLightness((hsl.lightness + 0.04).clamp(0.0, 0.55));
      final Color neonBase = neonHsl.toColor();
      final Color neonHighlight = HSLColor.fromColor(neonBase)
        .withLightness((neonHsl.lightness + 0.10).clamp(0.0, 0.65))
        .toColor();
          return Container(
            width: 140,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [neonHighlight, neonBase],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Book icon with circle background
                Builder(builder: (_) {
                  final darkerCircle = HSLColor.fromColor(neonBase)
                      .withLightness((neonHsl.lightness - 0.10).clamp(0.0, 0.55))
                      .toColor();
                  return Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: darkerCircle,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.book, color: Colors.white, size: 20),
                  );
                }),
                const SizedBox(height: 12),

                // Subject text
                Text(it.subject,
                    style: AppTextStyles.titleS(context).copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),

                // Session count
                Text('${it.sessionCount} Sessions',
                    style: AppTextStyles.bodyS(context).copyWith(
                      color: Colors.white.withOpacity(0.90),
                      fontWeight: FontWeight.w600,
                    )),
                const Spacer(),

                // View button
                SizedBox(
                  width: double.infinity,
                  height: 32,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.textDark,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50),
                      ),
                      elevation: 0,
                    ),
                    child: Text('View',
                        style: AppTextStyles.labelS(context).copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        )),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
