import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:agapai/ui/core/themes/colors.dart';

class DonutRating extends StatelessWidget {
  final double value; // 0..1
  final double size;
  final double strokeWidth;
  const DonutRating({super.key, required this.value, this.size = 110, this.strokeWidth = 12});

  Color _color(double v) {
    if (v >= 0.8) return Colors.green;
    if (v >= 0.6) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final pct = (value.clamp(0.0, 1.0) * 100).round();
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _DonutPainter(progress: 1.0, color: AppColors.gray.withOpacity(0.15), strokeWidth: strokeWidth),
          ),
            CustomPaint(
            size: Size(size, size),
            painter: _DonutPainter(progress: value.clamp(0, 1), color: _color(value), strokeWidth: strokeWidth),
          ),
          Text('$pct%', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20, color: AppColors.textDark)),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final double progress; final Color color; final double strokeWidth;
  _DonutPainter({required this.progress, required this.color, required this.strokeWidth});
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width/2, size.height/2);
    final radius = (size.width - strokeWidth)/2;
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const startAngle = -math.pi/2;
    final sweep = 2*math.pi*progress;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), startAngle, sweep, false, paint);
  }
  @override
  bool shouldRepaint(covariant _DonutPainter old) => old.progress!=progress || old.color!=color || old.strokeWidth!=strokeWidth;
}
