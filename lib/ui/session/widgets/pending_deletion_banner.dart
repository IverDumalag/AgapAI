import 'dart:async';
import 'package:flutter/material.dart';
import 'package:agapai/domain/models/pending_deletion_model.dart';

class PendingDeletionBanner extends StatefulWidget {
  final List<PendingDeletionModel> pendingDeletions;
  final VoidCallback? onUndoAll;
  final Function(int sessionId)? onUndoSingle;

  const PendingDeletionBanner({
    Key? key,
    required this.pendingDeletions,
    this.onUndoAll,
    this.onUndoSingle,
  }) : super(key: key);

  @override
  State<PendingDeletionBanner> createState() => _PendingDeletionBannerState();
}

class _PendingDeletionBannerState extends State<PendingDeletionBanner> {
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _startCountdownTimer();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _startCountdownTimer() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          // This will trigger a rebuild to update the countdown displays
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.pendingDeletions.isEmpty) {
      return const SizedBox.shrink();
    }

    final count = widget.pendingDeletions.length;
    final theme = Theme.of(context);

    // Find the shortest remaining time
    final shortestTime = widget.pendingDeletions
        .where((d) => !d.isExpired)
        .map((d) => d.timeUntilExpiry)
        .fold<Duration?>(null,
            (prev, current) => prev == null || current < prev ? current : prev);

    return Container(
      margin: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(
          color: theme.colorScheme.error.withOpacity(0.3),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  Icons.timer_outlined,
                  color: theme.colorScheme.onErrorContainer,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        count == 1
                            ? '1 session will be auto-deleted'
                            : '$count sessions will be auto-deleted',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onErrorContainer,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (shortestTime != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Next deletion in ${_formatDuration(shortestTime)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onErrorContainer
                                .withOpacity(0.8),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (widget.onUndoAll != null)
                  TextButton.icon(
                    onPressed: widget.onUndoAll,
                    icon: Icon(
                      Icons.undo,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                    label: Text(
                      'Undo All',
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            if (count <= 3) ...[
              const SizedBox(height: 8),
              ...widget.pendingDeletions
                  .map((deletion) => _buildSingleDeletionRow(
                        context,
                        deletion,
                        theme,
                      )),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSingleDeletionRow(
    BuildContext context,
    PendingDeletionModel deletion,
    ThemeData theme,
  ) {
    final timeRemaining = deletion.timeUntilExpiry;
    final isExpired = deletion.isExpired;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          const SizedBox(width: 28), // Indent to align with main content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  deletion.sessionName,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onErrorContainer.withOpacity(0.8),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  isExpired
                      ? 'Expired - will be deleted soon'
                      : 'Auto-delete in ${_formatDuration(timeRemaining)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isExpired
                        ? theme.colorScheme.error
                        : theme.colorScheme.onErrorContainer.withOpacity(0.6),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          if (widget.onUndoSingle != null)
            TextButton(
              onPressed: () => widget.onUndoSingle!(deletion.sessionId),
              child: Text(
                'Undo',
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    if (duration.isNegative || duration == Duration.zero) {
      return '0m 0s';
    }

    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes}m ${seconds}s';
  }
}
