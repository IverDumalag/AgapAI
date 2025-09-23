import 'package:flutter/material.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';

class ProfileHeader extends StatelessWidget {
  final String username;
  final String? avatarUrl;
  final bool isLoading;
  final int notificationCount;
  final VoidCallback? onNotificationTap;

  const ProfileHeader({
    super.key,
    required this.username,
    this.avatarUrl,
    this.isLoading = false,
    this.notificationCount = 0,
    this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primary,
            backgroundImage: !isLoading && avatarUrl != null && avatarUrl!.isNotEmpty 
                ? NetworkImage(avatarUrl!) 
                : null,
            child: isLoading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : (avatarUrl == null || avatarUrl!.isEmpty)
                    ? Text(
                        username.isNotEmpty ? username[0].toUpperCase() : 'U',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    : null,
          ),
          const SizedBox(width: 12),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Hello,',
                  style: AppTextStyles.bodyS(context).copyWith(
                    color: AppColors.textDark,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 1),
                isLoading
                    ? Container(
                        width: 80,
                        height: 16,
                        decoration: BoxDecoration(
                          color: AppColors.gray.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      )
                    : Text(
                        username.isNotEmpty ? username : 'User',
                        style: AppTextStyles.titleM(context).copyWith(
                          color: AppColors.textDark,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
              ],
            ),
          ),
          
          // Notification with badge
          Stack(
            clipBehavior: Clip.none, // Allow the badge to overflow
            children: [
              IconButton(
                onPressed: onNotificationTap,
                icon: Icon(
                  Icons.notifications_outlined,
                  color: AppColors.primary,
                  size: 24, 
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              if (notificationCount > 0)
                Positioned(
                  right: 3, // Position slightly outside the icon
                  top: 3,   // Position slightly above the icon
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle, // Make it circular
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Center(
                      child: Text(
                        notificationCount > 99 ? '99+' : notificationCount.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9, // Slightly smaller font
                          fontWeight: FontWeight.w600,
                          height: 1.1, // Adjust line height for better centering
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}