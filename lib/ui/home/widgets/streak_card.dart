import 'package:flutter/material.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';

class StreakCard extends StatelessWidget {
  const StreakCard({
    super.key,
    required this.streakDays,
    required this.points,
  });

  final int streakDays;
  final int points;

  @override
  Widget build(BuildContext context) {
  // Using centralized AppTextStyles & AppColors for consistency

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
      color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          // Left column
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Points row
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 20),
                    const SizedBox(width: 8),
                    Text('$points points', style: AppTextStyles.titleM(context)),
                  ],
                ),
                const SizedBox(height: 16),

                // Streak number
                Text('$streakDays', style: AppTextStyles.h2(context).copyWith(color: AppColors.primary)),
                Text('day streak!', style: AppTextStyles.titleL(context).copyWith(color: AppColors.primary)),
                const SizedBox(height: 16),

                // Motivational text
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('You\'re making progress each day.', style: AppTextStyles.bodyS(context)),
                    Text('Keep learning!', style: AppTextStyles.bodyS(context)),
                  ],
                ),
              ],
            ),
          ),

          // Right column - Image
          Expanded(
            flex: 1,
            child: Image.asset(
              'assets/images/image_woman_and_screen.png',
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}
