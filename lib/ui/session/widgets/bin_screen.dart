import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/session/view_model/session_view_model.dart';
import 'package:agapai/domain/models/pending_deletion_model.dart';

class BinScreen extends StatefulWidget {
  const BinScreen({Key? key}) : super(key: key);

  @override
  State<BinScreen> createState() => _BinScreenState();
}

class _BinScreenState extends State<BinScreen> {
  Set<int> _selectedItems = {};
  bool _isSelectionMode = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _toggleSelection(int sessionId) {
    setState(() {
      if (_selectedItems.contains(sessionId)) {
        _selectedItems.remove(sessionId);
      } else {
        _selectedItems.add(sessionId);
        // Add haptic feedback when selecting
        HapticFeedback.selectionClick();
      }
      _isSelectionMode = _selectedItems.isNotEmpty;
    });
  }

  void _selectAll(List<PendingDeletionModel> items) {
    setState(() {
      _selectedItems = items.map((item) => item.sessionId).toSet();
      _isSelectionMode = true;
    });
  }

  void _unselectAll() {
    setState(() {
      _selectedItems.clear();
      _isSelectionMode = false;
    });
  }

  void _deleteSelectedItems(SessionsTabViewModel vm) async {
    if (_selectedItems.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Items Immediately'),
        content: Text(
          'Are you sure you want to permanently delete ${_selectedItems.length} item(s)? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();

              // Delete selected items immediately
              int deletedCount = 0;
              for (final sessionId in _selectedItems) {
                // Remove from pending and delete from database
                await vm.permanentlyDeleteSingleSession(sessionId);
                deletedCount++;
              }

              _unselectAll();

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('$deletedCount item(s) deleted permanently'),
                    backgroundColor: Colors.red,
                  ),
                );
              }

              // If no items left, go back
              if (vm.pendingDeletions.isEmpty) {
                Navigator.of(context).pop();
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _restoreAllItems(SessionsTabViewModel vm) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore All Items'),
        content: Text(
          'Are you sure you want to restore all ${vm.pendingDeletions.length} item(s)?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();

              final itemCount = vm.pendingDeletions.length;
              await vm.restoreAllPendingSessions();

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('$itemCount item(s) restored'),
                    backgroundColor: Colors.green,
                  ),
                );

                // Go back since all items are restored
                Navigator.of(context).pop();
              }
            },
            child: const Text('Restore All'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SessionsTabViewModel>(
      builder: (context, vm, child) {
        final pendingDeletions = vm.pendingDeletions;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Deleted Sessions',
                  style: AppTextStyles.titleL(context).copyWith(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (_isSelectionMode)
                  Text(
                    '${_selectedItems.length} selected',
                    style: AppTextStyles.bodyS(context).copyWith(
                      color: AppColors.primary,
                    ),
                  ),
              ],
            ),
            actions: [
              if (pendingDeletions.isNotEmpty) ...[
                if (_isSelectionMode) ...[
                  TextButton(
                    onPressed: _unselectAll,
                    child: const Text('Cancel'),
                  ),
                  IconButton(
                    onPressed: () => _deleteSelectedItems(vm),
                    icon: const Icon(Icons.delete_forever, color: Colors.red),
                    tooltip: 'Delete selected items immediately',
                  ),
                ] else ...[
                  TextButton(
                    onPressed: () => _selectAll(pendingDeletions),
                    child: const Text('Select All'),
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'restore_all',
                        child: Row(
                          children: [
                            Icon(Icons.restore, size: 20),
                            SizedBox(width: 8),
                            Text('Restore All'),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) {
                      if (value == 'restore_all') {
                        _restoreAllItems(vm);
                      }
                    },
                  ),
                ],
              ],
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1.0),
              child: Container(
                color: AppColors.gray.withOpacity(0.1),
                height: 1.0,
              ),
            ),
          ),
          body: Column(
            children: [
              if (pendingDeletions.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.orange),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${pendingDeletions.length} session(s) in recycle bin - can be restored or permanently deleted',
                          style: AppTextStyles.bodyS(context).copyWith(
                            color: Colors.orange.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: pendingDeletions.isEmpty
                    ? _buildEmptyState()
                    : _buildPendingDeletionsList(vm, pendingDeletions),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.delete_outline,
            size: 80,
            color: AppColors.gray.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No deleted sessions',
            style: AppTextStyles.titleM(context).copyWith(
              color: AppColors.gray,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Deleted sessions will appear here temporarily\nbefore being permanently removed.',
            style: AppTextStyles.bodyM(context).copyWith(
              color: AppColors.gray,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPendingDeletionsList(
      SessionsTabViewModel vm, List<PendingDeletionModel> pendingDeletions) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: pendingDeletions.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final deletion = pendingDeletions[index];
        final isSelected = _selectedItems.contains(deletion.sessionId);

        return GestureDetector(
          onLongPress: () {
            HapticFeedback.mediumImpact();
            _toggleSelection(deletion.sessionId);
          },
          onTap: _isSelectionMode
              ? () => _toggleSelection(deletion.sessionId)
              : null,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primary.withOpacity(0.1)
                  : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.gray.withOpacity(0.2),
                width: isSelected ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                if (_isSelectionMode)
                  Container(
                    margin: const EdgeInsets.only(right: 12),
                    child: Icon(
                      isSelected
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: isSelected ? AppColors.primary : AppColors.gray,
                    ),
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        deletion.sessionName,
                        style: AppTextStyles.titleS(context).copyWith(
                          color: AppColors.textDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            size: 16,
                            color: AppColors.gray,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Marked for deletion',
                            style: AppTextStyles.bodyS(context).copyWith(
                              color: AppColors.gray,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (!_isSelectionMode) ...[
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: () async {
                      await vm.restoreSession(deletion.sessionId);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${deletion.sessionName} restored'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    },
                    child: const Text('Restore'),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
