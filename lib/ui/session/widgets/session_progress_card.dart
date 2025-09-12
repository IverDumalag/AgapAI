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
    required this.rating, // 0..1
    this.donutSize = 60,
    this.description,
    this.isBookmarked = false,
    this.onBookmarkTap,
    this.onTap,
  });

  final String subject;
  final String title;
  final DateTime date;
  final int durationSeconds;
  final double rating;
  final double donutSize;
  final String? description;
  final bool isBookmarked;
  final VoidCallback? onBookmarkTap;
  final VoidCallback? onTap;

  String _formatDuration(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    if (minutes == 1) {
      return '$minutes minute';
    }
    return '$minutes minutes';
  }

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.gray.withValues(alpha: 0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with progress circle and subject tag
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DonutChart(rating: rating, size: donutSize),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getSubjectColor(subject),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      subject,
                      style: AppTextStyles.labelS(context).copyWith(
                        color: _getSubjectTextColor(subject),
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: onBookmarkTap,
                    child: Icon(
                      isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                      color: isBookmarked ? AppColors.primary : AppColors.gray.withValues(alpha: 0.6),
                      size: 20,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Course title
          Text(
            title,
            style: AppTextStyles.titleM(context).copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
              fontSize: 18,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          
          // Description
          if (description != null) ...[
            Text(
              description!,
              style: AppTextStyles.bodyS(context).copyWith(
                color: AppColors.gray,
                fontSize: 13,
                height: 1.4,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),
          ],
          
          // Bottom row with teacher info and duration
          Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: AppColors.gray.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.person,
                  size: 12,
                  color: AppColors.gray,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                _getTeacherName(subject),
                style: AppTextStyles.labelS(context).copyWith(
                  color: AppColors.textDark,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.headphones,
                size: 14,
                color: AppColors.gray,
              ),
              const SizedBox(width: 4),
              Text(
                '${(rating * 100).round()}',
                style: AppTextStyles.labelS(context).copyWith(
                  color: AppColors.gray,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                _formatDuration(durationSeconds),
                style: AppTextStyles.labelS(context).copyWith(
                  color: AppColors.gray,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: card,
      );
    }
    return card;
  }

  Color _getSubjectColor(String subject) {
    // Consistent light blue background for all categories
    return const Color(0xFFE3F2FD); // Light Blue
  }

  Color _getSubjectTextColor(String subject) {
    // Consistent blue text for all categories
    return const Color(0xFF1976D2); // Blue
  }

  String _getTeacherName(String subject) {
    switch (subject.toUpperCase()) {
      case 'SCIENCE':
      case 'CHEMISTRY':
        return 'Dr. Rodriguez';
      case 'HISTORY':
        return 'Dr. Thompson';
      case 'TECHNOLOGY':
        return 'Prof. Chen';
      case 'ENGLISH':
        return 'Ms. Johnson';
      case 'BIOLOGY':
        return 'Dr. Martinez';
      default:
        return 'Instructor';
    }
  }
}

class _DonutChart extends StatelessWidget {
  final double rating;
  final double size;
  const _DonutChart({required this.rating, required this.size});

  Color _getRatingColor(double rating) {
    if (rating >= 0.8) return const Color(0xFF4CAF50); // Green
    if (rating >= 0.6) return const Color(0xFFFF9800); // Orange  
    return const Color(0xFFF44336); // Red
  }

  @override
  Widget build(BuildContext context) {
    final percentage = (rating * 100).round();
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _DonutPainter(
              progress: 1.0, 
              color: AppColors.gray.withValues(alpha: 0.2), 
              strokeWidth: 8
            ),
          ),
          CustomPaint(
            size: Size(size, size),
            painter: _DonutPainter(
              progress: rating.clamp(0.0, 1.0), 
              color: _getRatingColor(rating), 
              strokeWidth: 8
            ),
          ),
          Center(
            child: Text(
              '$percentage%', 
              style: AppTextStyles.labelS(context).copyWith(
                fontWeight: FontWeight.w700, 
                fontSize: 12, 
                color: AppColors.textDark
              )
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
  _DonutPainter({required this.progress, required this.color, required this.strokeWidth});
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
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), startAngle, sweepAngle, false, paint);
  }
  @override
  bool shouldRepaint(covariant _DonutPainter old) =>
      old.progress != progress || old.color != color || old.strokeWidth != strokeWidth;
}
