import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';

class SessionProgressCard extends StatelessWidget {
  const SessionProgressCard({
    super.key,
    required this.subject,
    required this.title,
    required this.date,
    required this.durationSeconds,
    required this.rating, // Can be 0-1 (legacy) or 1-100 (new)
    this.isRatingPercentage = false, // If true, rating is already 1-100
    this.donutSize = 64,
    this.listens = 0,
    this.isBookmarked = false,
    this.onBookmarkTap,
    this.onTap,
    required this.uploader,
    this.onEdit,
    this.onDelete,
    this.isPublic = false,
    this.showPublicBadge = true,
    this.showMenu = true,
  });

  final String subject;
  final String title;
  final DateTime date;
  final int durationSeconds;
  final double rating;
  final bool isRatingPercentage; // If true, rating is already 1-100
  final double donutSize;
  final int listens;
  final bool isBookmarked;
  final VoidCallback? onBookmarkTap;
  final VoidCallback? onTap;
  final String uploader;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool isPublic;
  final bool showPublicBadge;
  final bool showMenu;

  String _formatDuration(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(1, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    // Get the first letter of the first name
    final String firstLetter =
        uploader.isNotEmpty ? uploader.split(' ').first[0].toUpperCase() : 'U';

    final card = Container(
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 250, 250, 255),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.gray.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _DonutChart(
                rating: rating,
                size: donutSize,
                isRatingPercentage: isRatingPercentage,
              ),
              const SizedBox(width: 16),

              // Right column: Title, Description, Listens & Duration
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.titleM(context).copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    // Uploader with avatar
                    Row(
                      children: [
                        Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              firstLetter,
                              style: AppTextStyles.labelS(context).copyWith(
                                color: AppColors.primary,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            uploader,
                            style: AppTextStyles.bodyS(context).copyWith(
                              color: AppColors.textDark,
                              fontSize: 12,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Listens and Duration row
                    Row(
                      children: [
                        Icon(Icons.headphones,
                            size: 14,
                            color: AppColors.gray.withValues(alpha: 0.7)),
                        const SizedBox(width: 4),
                        Text(
                          '$listens',
                          style: AppTextStyles.labelS(context).copyWith(
                            color: AppColors.gray,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Icon(Icons.schedule,
                            size: 14,
                            color: AppColors.gray.withValues(alpha: 0.7)),
                        const SizedBox(width: 4),
                        Text(
                          _formatDuration(durationSeconds),
                          style: AppTextStyles.labelS(context).copyWith(
                            color: AppColors.gray,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Public/Private Badge
                        if (showPublicBadge) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: isPublic
                                  ? AppColors.primary.withValues(alpha: 0.1)
                                  : Colors.grey.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isPublic ? Icons.public : Icons.lock,
                                  size: 12,
                                  color: isPublic
                                      ? AppColors.primary
                                      : AppColors.gray,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  isPublic ? 'Public' : 'Private',
                                  style: AppTextStyles.labelS(context).copyWith(
                                    color: isPublic
                                        ? AppColors.primary
                                        : AppColors.gray,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (showMenu)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.archive),
                          SizedBox(width: 8),
                          Text('Archive'),
                        ],
                      ),
                    ),
                  ],
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        onEdit?.call();
                        break;
                      case 'delete':
                        onDelete?.call();
                        break;
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );

    return card;
  }
}

class _DonutChart extends StatelessWidget {
  final double rating;
  final double size;
  final bool isRatingPercentage;

  const _DonutChart({
    required this.rating,
    required this.size,
    this.isRatingPercentage = false,
  });

  Color _getRatingColor(double rating) {
    // Convert to 0-1 scale for color calculation if needed
    final normalizedRating = isRatingPercentage ? rating / 100.0 : rating;
    if (normalizedRating >= 0.8) return const Color(0xFF4CAF50);
    if (normalizedRating >= 0.6) return const Color(0xFFFF9800);
    return const Color(0xFFF44336);
  }

  @override
  Widget build(BuildContext context) {
    // Calculate percentage and progress values
    final percentage =
        isRatingPercentage ? rating.round() : (rating * 100).round();

    final progress = isRatingPercentage
        ? (rating / 100.0).clamp(0.0, 1.0)
        : rating.clamp(0.0, 1.0);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _DonutPainter(
              progress: 1.0,
              color: AppColors.gray.withValues(alpha: 0.15),
              strokeWidth: 7,
            ),
          ),
          CustomPaint(
            size: Size(size, size),
            painter: _DonutPainter(
              progress: progress,
              color: _getRatingColor(rating),
              strokeWidth: 8,
            ),
          ),
          Text(
            '$percentage%',
            style: AppTextStyles.labelS(context).copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 12,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;
  _DonutPainter(
      {required this.progress, required this.color, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), startAngle,
        sweepAngle, false, paint);
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.strokeWidth != strokeWidth;
}
