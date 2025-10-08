import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/session/view_model/selected_session_view_model.dart';

class ShareSessionBottomSheet extends StatelessWidget {
  const ShareSessionBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SelectedSessionViewModel>();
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

          // Header with Toggle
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
              Switch.adaptive(
                value: vm.isPublic,
                activeColor: AppColors.primary,
                onChanged: (val) {
                  vm.setPublic(val);
                },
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
                    vm.isPublic
                        ? "This session is public. Anyone with the link can view it."
                        : "This session is private. Only you can view it.",
                    style: AppTextStyles.bodyS(context).copyWith(
                      color: vm.isPublic
                          ? AppColors.textDark
                          : AppColors.gray,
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
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: Icon(vm.isPublic ? Icons.link : Icons.public),
              label: Text(
                vm.isPublic ? "Copy Share Link" : "Make Public & Share",
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              onPressed: () {
                if (vm.isPublic) {
                  // Already public, just copy the link
                  vm.copyShareLink(context);
                } else {
                  // Make public first, then copy the link
                  vm.makePublicAndShare(context);
                }
              },
            ),
          ),

          const SizedBox(height: 12),

          // Info Text
          Text(
            "Toggle session visibility to control sharing. Public sessions generate shareable links.",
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