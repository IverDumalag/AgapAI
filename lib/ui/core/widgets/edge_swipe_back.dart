import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Wrap a page with this to allow swiping from the left screen edge
/// to navigate back (cross-platform). On iOS the native back gesture
/// already works, but this enables similar UX on Android.
class EdgeSwipeBack extends StatefulWidget {
  final Widget child;
  final double edgeWidth;
  final double triggerDistance;

  const EdgeSwipeBack({
    super.key,
    required this.child,
    this.edgeWidth = 32,
    this.triggerDistance = 80,
  });

  @override
  State<EdgeSwipeBack> createState() => _EdgeSwipeBackState();
}

class _EdgeSwipeBackState extends State<EdgeSwipeBack> {
  double? _startX;
  bool _popped = false;

  void _handleStart(DragStartDetails d) {
    if (d.globalPosition.dx <= widget.edgeWidth) {
      _startX = d.globalPosition.dx;
      _popped = false;
    } else {
      _startX = null;
    }
  }

  void _handleUpdate(DragUpdateDetails d) {
    if (_startX == null || _popped) return;
    final delta = d.globalPosition.dx - _startX!;
    if (delta >= widget.triggerDistance) {
      if (context.canPop()) {
        _popped = true;
        context.pop();
      }
    }
  }

  void _handleEnd(DragEndDetails d) {
    _startX = null;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: _handleStart,
      onHorizontalDragUpdate: _handleUpdate,
      onHorizontalDragEnd: _handleEnd,
      child: widget.child,
    );
  }
}
