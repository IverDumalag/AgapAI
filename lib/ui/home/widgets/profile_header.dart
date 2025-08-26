import 'package:agapai/ui/home/view_model/home_view_models.dart';
import 'package:flutter/material.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:provider/provider.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.username,
    this.imageUrl,
    this.onBellTap,
  });

  final String username;
  final String? imageUrl;
  final VoidCallback? onBellTap;

  @override
  Widget build(BuildContext context) {
    final homeVM = context.watch<HomeTabViewModel>();

    if (homeVM.isLoading) {
      return const CircularProgressIndicator();
    }

    return Row(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundImage:
              homeVM.avatarUrl != null ? NetworkImage(homeVM.avatarUrl!) : null,
          child: homeVM.avatarUrl == null ? const Icon(Icons.person) : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hello,',
                  style: AppTextStyles.bodyM(context)
                      .copyWith(color: AppColors.textDark)),
              Text(
                '${homeVM.firstName.isNotEmpty ? homeVM.firstName : username}!',
                style: AppTextStyles.titleL(context).copyWith(
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.notifications,
              size: 24, color: AppColors.primary),
          onPressed: onBellTap,
          tooltip: 'Notifications',
        ),
      ],
    );
  }
}
