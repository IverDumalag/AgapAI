import 'package:flutter/material.dart';
import 'package:agapai/domain/models/pending_deletion_model.dart';

class ExitConfirmationDialog extends StatelessWidget {
  final List<PendingDeletionModel> pendingDeletions;
  final VoidCallback? onConfirmExit;
  final VoidCallback? onCancel;
  final VoidCallback? onUndoAll;

  const ExitConfirmationDialog({
    Key? key,
    required this.pendingDeletions,
    this.onConfirmExit,
    this.onCancel,
    this.onUndoAll,
  }) : super(key: key);

  static Future<bool?> show(
    BuildContext context, {
    required List<PendingDeletionModel> pendingDeletions,
    VoidCallback? onConfirmExit,
    VoidCallback? onUndoAll,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => ExitConfirmationDialog(
        pendingDeletions: pendingDeletions,
        onConfirmExit: () {
          onConfirmExit?.call();
          Navigator.of(context).pop(true);
        },
        onCancel: () => Navigator.of(context).pop(false),
        onUndoAll: () {
          onUndoAll?.call();
          Navigator.of(context).pop(false);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final count = pendingDeletions.length;

    return AlertDialog(
      title: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: theme.colorScheme.error,
            size: 24,
          ),
          const SizedBox(width: 8),
          const Text('Pending Deletions'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            count == 1
                ? 'You have 1 session marked for deletion:'
                : 'You have $count sessions marked for deletion:',
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 12),
          Container(
            constraints: const BoxConstraints(maxHeight: 200),
            child: SingleChildScrollView(
              child: Column(
                children: pendingDeletions.map((deletion) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      children: [
                        Icon(
                          Icons.fiber_manual_record,
                          size: 6,
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            deletion.sessionName,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color:
                                  theme.colorScheme.onSurface.withOpacity(0.8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.errorContainer.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: theme.colorScheme.error.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: theme.colorScheme.error,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'If you exit now, these sessions will be permanently deleted and cannot be recovered.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: onCancel,
          child: const Text('Stay'),
        ),
        if (onUndoAll != null)
          TextButton(
            onPressed: onUndoAll,
            child: Text(
              'Undo All Deletions',
              style: TextStyle(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        FilledButton(
          onPressed: onConfirmExit,
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.error,
            foregroundColor: theme.colorScheme.onError,
          ),
          child: const Text('Delete & Exit'),
        ),
      ],
    );
  }
}
