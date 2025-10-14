import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/session/view_model/selected_session_view_model.dart';

class ShareSessionBottomSheet extends StatelessWidget {
  const ShareSessionBottomSheet({super.key});

  Future<void> _showMakePublicConfirmation(
    BuildContext context,
    SelectedSessionViewModel vm,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.public, color: AppColors.primary),
              const SizedBox(width: 12),
              const Text('Make Session Public?'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Making this session public will:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              _buildConfirmationPoint(
                Icons.visibility,
                'Allow anyone to view this session',
              ),
              const SizedBox(height: 8),
              _buildConfirmationPoint(
                Icons.link,
                'Enable sharing via link',
              ),
              const SizedBox(height: 8),
              _buildConfirmationPoint(
                Icons.search,
                'Make it discoverable in explore',
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'You can make it private again later',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textDark,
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
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                'Cancel',
                style: TextStyle(color: AppColors.gray),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Make Public'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await vm.setPublic(true);
    }
  }

  Widget _buildConfirmationPoint(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 14),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SelectedSessionViewModel>();
    final isOwner = vm.isOwner;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        32 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle Bar
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.gray.withOpacity(0.3),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 18),

          // Header with Toggle (only for owners)
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.ios_share_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Share Session',
                style: AppTextStyles.titleM(context).copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const Spacer(),
              // Only show toggle if user owns the session
              if (isOwner)
                Switch.adaptive(
                  value: vm.isPublic,
                  activeColor: AppColors.primary,
                  onChanged: (val) async {
                    if (!vm.isPublic && val) {
                      // Changing to public, show confirmation
                      await _showMakePublicConfirmation(context, vm);
                    } else {
                      // Changing to private, no confirmation needed
                      await vm.setPublic(val);
                    }
                  },
                ),
              // Show lock icon if not owner
              if (!isOwner)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.gray.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        vm.isPublic ? Icons.public : Icons.lock,
                        size: 16,
                        color: AppColors.gray,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        vm.isPublic ? 'Public' : 'Private',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.gray,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),

          // Status Message
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: vm.isPublic
                  ? AppColors.primary.withOpacity(0.05)
                  : AppColors.gray.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: vm.isPublic
                    ? AppColors.primary.withOpacity(0.2)
                    : AppColors.gray.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  vm.isPublic ? Icons.public : Icons.lock_outline,
                  color: vm.isPublic ? AppColors.primary : AppColors.gray,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isOwner
                        ? (vm.isPublic
                            ? "This session is public. Anyone with the link can view it."
                            : "This session is private. Only you can view it.")
                        : (vm.isPublic
                            ? "This is a public session. You can share the link."
                            : "This is a private session. You cannot share it."),
                    style: AppTextStyles.bodyS(context).copyWith(
                      color: vm.isPublic ? AppColors.textDark : AppColors.gray,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Share Button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: vm.isPublic
                    ? AppColors.primary
                    : AppColors.gray.withOpacity(0.3),
                foregroundColor: vm.isPublic ? Colors.white : AppColors.gray,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: Icon(
                vm.isPublic
                    ? Icons.link
                    : (isOwner ? Icons.public : Icons.lock),
              ),
              label: Text(
                vm.isPublic
                    ? "Copy Share Link"
                    : (isOwner ? "Make Public & Share" : "Session is Private"),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              onPressed: vm.isPublic
                  ? () {
                      // Already public, just copy the link
                      vm.copyShareLink(context);
                    }
                  : (isOwner
                      ? () async {
                          // Owner can make public first
                          await _showMakePublicConfirmation(context, vm);
                          // If made public, copy link
                          if (vm.isPublic) {
                            vm.copyShareLink(context);
                          }
                        }
                      : null), // Non-owners can't share private sessions
            ),
          ),

          const SizedBox(height: 12),

          // Info Text
          Text(
            isOwner
                ? "Toggle session visibility to control sharing. Public sessions generate shareable links."
                : "Only the session owner can change visibility settings.",
            style: AppTextStyles.bodyS(context).copyWith(
              color: AppColors.gray,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
