import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';

/// Reusable session progress card with circular progress (donut) chart.
/// Use across home (recent sessions) and sessions tab.
class SessionProgressCard extends StatelessWidget {
  const SessionProgressCard({
    super.key,
    required this.subject,
    required this.title,
    required this.date,
    required this.durationSeconds,
    required this.rating, // 0..1
    this.donutSize = 60,
  this.onTap,
  });

  final String subject;
  final String title;
  final DateTime date;
  final int durationSeconds;
  final double rating;
  final double donutSize;
  final VoidCallback? onTap;

  String _formatDuration(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('MMMM d, yyyy');
  final card = Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(subject, style: AppTextStyles.labelM(context).copyWith(color: AppColors.primary)),
                const SizedBox(height: 4),
                Text(title,
                    style: AppTextStyles.titleM(context).copyWith(fontWeight: FontWeight.w700, color: AppColors.textDark),
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text('${df.format(date)} • ${_formatDuration(durationSeconds)}',
                    style: AppTextStyles.labelM(context).copyWith(color: AppColors.gray)),
              ],
            ),
          ),
          _DonutChart(rating: rating, size: donutSize),
        ],
      ),
    );
    if (onTap != null) {
      return InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: card,
      );
    }
    return card;
  }
}

class _DonutChart extends StatelessWidget {
  final double rating;
  final double size;
  const _DonutChart({required this.rating, required this.size});

  Color _getRatingColor(double rating) {
    if (rating >= 0.8) return Colors.green;
    if (rating >= 0.6) return Colors.orange;
    return Colors.red;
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
            painter: _DonutPainter(progress: 1.0, color: const Color.fromARGB(56, 164, 164, 164), strokeWidth: 10),
          ),
          CustomPaint(
            size: Size(size, size),
            painter: _DonutPainter(progress: rating.clamp(0.0, 1.0), color: _getRatingColor(rating), strokeWidth: 10),
          ),
          Center(
            child: Text('$percentage%', style: AppTextStyles.labelS(context).copyWith(fontWeight: FontWeight.w700, fontSize: 11, color: AppColors.textDark)),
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
