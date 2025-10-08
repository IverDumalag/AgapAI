import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/session/view_model/session_view_model.dart';
import 'package:agapai/domain/models/session_archive_model.dart';
import 'package:agapai/ui/session/widgets/session_progress_card.dart';

class BinScreen extends StatefulWidget {
  const BinScreen({Key? key}) : super(key: key);

  @override
  State<BinScreen> createState() => _BinScreenState();
}

class _BinScreenState extends State<BinScreen> {
  Set<int> _selectedItems = {};
  bool _isSelectionMode = false;
  List<SessionArchiveModel> _archivedSessions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadArchivedSessions();
  }

  Future<void> _loadArchivedSessions() async {
    setState(() {
      _isLoading = true;
    });

    final vm = Provider.of<SessionsTabViewModel>(context, listen: false);

    // Refresh the archived sessions count to ensure consistency
    await vm.refreshArchivedSessionsCount();

    // Get archived sessions
    final archivedSessions = await vm.getArchivedSessions();

    setState(() {
      _archivedSessions = archivedSessions;
      _isLoading = false;
    });

    // Log results for debugging
    print('BinScreen: Loaded ${archivedSessions.length} archived sessions');
    if (archivedSessions.isEmpty) {
      print(
          'BinScreen: No archived sessions found - check authentication state and database');
    }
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

  void _selectAll(List<SessionArchiveModel> items) {
    setState(() {
      _selectedItems = items.map((item) => item.originalSessionId).toSet();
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
        title: const Text('Delete Items Permanently'),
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

              // Delete selected archived sessions permanently
              int deletedCount = 0;
              for (final sessionId in _selectedItems) {
                final success =
                    await vm.permanentlyDeleteArchivedSession(sessionId);
                if (success) deletedCount++;
              }

              _unselectAll();
              await _loadArchivedSessions(); // Reload the list

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('$deletedCount item(s) deleted permanently'),
                    backgroundColor: Colors.red,
                  ),
                );
              }

              // If no items left, go back
              if (_archivedSessions.isEmpty) {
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
          'Are you sure you want to restore all ${_archivedSessions.length} item(s)?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();

              final itemCount = _archivedSessions.length;
              final success = await vm.restoreAllArchivedSessions();

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success
                        ? '$itemCount item(s) restored'
                        : 'Failed to restore some items'),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );

                if (success) {
                  // Go back since all items are restored
                  Navigator.of(context).pop();
                } else {
                  // Reload the list to show remaining items
                  await _loadArchivedSessions();
                }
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
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Archived Sessions',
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
              if (_archivedSessions.isNotEmpty) ...[
                if (_isSelectionMode) ...[
                  TextButton(
                    onPressed: _unselectAll,
                    child: const Text('Cancel'),
                  ),
                  IconButton(
                    onPressed: () => _deleteSelectedItems(vm),
                    icon: const Icon(Icons.delete_forever, color: Colors.red),
                    tooltip: 'Delete selected items permanently',
                  ),
                ] else ...[
                  TextButton(
                    onPressed: () => _selectAll(_archivedSessions),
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
          body: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    if (_archivedSessions.isNotEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border:
                              Border.all(color: Colors.orange.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, color: Colors.orange),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${_archivedSessions.length} archived session(s) - can be restored or permanently deleted',
                                style: AppTextStyles.bodyS(context).copyWith(
                                  color: Colors.orange.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Expanded(
                      child: _archivedSessions.isEmpty
                          ? _buildEmptyState()
                          : _buildArchivedSessionsList(vm, _archivedSessions),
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
            Icons.archive_outlined,
            size: 80,
            color: AppColors.gray.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No archived sessions',
            style: AppTextStyles.titleM(context).copyWith(
              color: AppColors.gray,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Deleted sessions will appear here archived\nuntil permanently removed or restored.',
            style: AppTextStyles.bodyM(context).copyWith(
              color: AppColors.gray,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildArchivedSessionsList(
      SessionsTabViewModel vm, List<SessionArchiveModel> archivedSessions) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: archivedSessions.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final archive = archivedSessions[index];
        final isSelected = _selectedItems.contains(archive.originalSessionId);

        // Calculate overall score if available, otherwise use a default
        final overallScore = archive.overallScore ?? 0.0;

        // Calculate duration in seconds
        final durationSeconds = archive.duration?.inSeconds ?? 0;

        return GestureDetector(
          onLongPress: () {
            HapticFeedback.mediumImpact();
            _toggleSelection(archive.originalSessionId);
          },
          onTap: _isSelectionMode
              ? () => _toggleSelection(archive.originalSessionId)
              : null,
          child: Container(
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primary.withOpacity(0.1)
                  : const Color.fromARGB(255, 250, 250, 255),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.gray.withOpacity(0.2),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: _isSelectionMode
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          margin: const EdgeInsets.only(right: 12),
                          child: Icon(
                            isSelected
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            color:
                                isSelected ? AppColors.primary : AppColors.gray,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                archive.sessionName,
                                style: AppTextStyles.titleS(context).copyWith(
                                  color: AppColors.textDark,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(
                                    Icons.archive_outlined,
                                    size: 16,
                                    color: AppColors.gray,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Archived ${_formatArchiveDate(archive.archivedAt)}',
                                    style:
                                        AppTextStyles.bodyS(context).copyWith(
                                      color: AppColors.gray,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                : Stack(
                    children: [
                      SessionProgressCard(
                        subject:
                            archive.summaryText, // Use summary text as subject
                        title: archive.sessionName,
                        date: archive.sessionDateCreated,
                        durationSeconds: durationSeconds,
                        rating: overallScore,
                        isRatingPercentage: true,
                        donutSize: 60,
                        listens: archive.numOfListens,
                        isBookmarked: false,
                        onBookmarkTap: () {},
                        onTap: null, // Disable tap for archived sessions
                        uploader:
                            'Archived Session', // Could be improved with actual user data
                        onEdit: null,
                        onDelete: null,
                        isPublic: archive.isPublic,
                        showMenu: false,
                        showPublicBadge: false,
                      ),
                      // Custom restore button overlay
                      Positioned(
                        top: 0,
                        bottom: 0,
                        right: 16,
                        child: Center(
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: TextButton(
                              onPressed: () async {
                                final success = await vm.restoreArchivedSession(
                                    archive.originalSessionId);
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(success
                                          ? '${archive.sessionName} restored'
                                          : 'Failed to restore ${archive.sessionName}'),
                                      backgroundColor:
                                          success ? Colors.green : Colors.red,
                                    ),
                                  );

                                  if (success) {
                                    await _loadArchivedSessions(); // Refresh the list
                                    if (_archivedSessions.isEmpty) {
                                      Navigator.of(context)
                                          .pop(); // Go back if no more items
                                    }
                                  }
                                }
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 4),
                                minimumSize: Size.zero,
                              ),
                              child: const Text(
                                'Restore',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  String _formatArchiveDate(DateTime archivedAt) {
    final now = DateTime.now();
    final difference = now.difference(archivedAt);

    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes == 1 ? '' : 's'} ago';
    } else {
      return 'Just now';
    }
  }
}
