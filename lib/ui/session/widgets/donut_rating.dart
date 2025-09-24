import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:agapai/ui/core/themes/colors.dart';

class DonutRating extends StatelessWidget {
  final double value; // Can be 0-1 or 1-100 scale
  final double size;
  final double strokeWidth;
  final bool isValuePercentage; // If true, value is 1-100 scale

  const DonutRating({
    super.key,
    required this.value,
    this.size = 110,
    this.strokeWidth = 12,
    this.isValuePercentage = false,
  });

  Color _color(double v) {
    // Normalize to 0-1 scale for color calculation
    final normalizedValue = isValuePercentage ? v / 100.0 : v;
    if (normalizedValue >= 0.8) return Colors.green;
    if (normalizedValue >= 0.6) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    // Calculate percentage and progress values
    final pct = isValuePercentage
        ? value.round()
        : (value.clamp(0.0, 1.0) * 100).round();

    final progress = isValuePercentage
        ? (value / 100.0).clamp(0.0, 1.0)
        : value.clamp(0.0, 1.0);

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
                color: AppColors.gray.withOpacity(0.15),
                strokeWidth: strokeWidth),
          ),
          CustomPaint(
            size: Size(size, size),
            painter: _DonutPainter(
                progress: progress,
                color: _color(value),
                strokeWidth: strokeWidth),
          ),
          Text('$pct%',
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                  color: AppColors.textDark)),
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
    final sweep = 2 * math.pi * progress;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), startAngle,
        sweep, false, paint);
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.strokeWidth != strokeWidth;
}
