import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:agapai/ui/home/view_model/home_view_models.dart';
import 'dart:math' as math;

class RecentSessions extends StatelessWidget {
  const RecentSessions({super.key, required this.items});
  final List<RecentSessionItem> items;

  String _formatDuration(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final df = DateFormat('MMMM d, yyyy');
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final it = items[i];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceVariant,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              // Left column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      it.subject,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      it.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${df.format(it.dateCreated)} • ${_formatDuration(it.sessionLength)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 16),

              DonutChart(
                rating: it.sessionRating,
                size: 60,
              ),
            ],
          ),
        );
      },
    );
  }
}

class DonutChart extends StatelessWidget {
  const DonutChart({
    super.key,
    required this.rating,
    required this.size,
  });

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percentage = (rating * 100).round();

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          // Background circle
          CustomPaint(
            size: Size(size, size),
            painter: DonutPainter(
              progress: 1.0,
              color: theme.colorScheme.outline.withOpacity(0.2),
              strokeWidth: 5, // Increased stroke width
            ),
          ),
          // Progress circle
          CustomPaint(
            size: Size(size, size),
            painter: DonutPainter(
              progress: rating,
              color: _getRatingColor(rating, theme),
              strokeWidth: 5, // Increased stroke width
            ),
          ),
          // Center text
          Center(
            child: Text(
              '$percentage%',
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getRatingColor(double rating, ThemeData theme) {
    if (rating >= 0.8) return Colors.green;
    if (rating >= 0.6) return Colors.orange;
    return Colors.red;
  }
}

class DonutPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;

  DonutPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const startAngle = -math.pi / 2; // Start from top
    final sweepAngle = 2 * math.pi * progress;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
