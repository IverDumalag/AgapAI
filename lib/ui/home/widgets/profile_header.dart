import 'package:flutter/material.dart';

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
    final theme = Theme.of(context).textTheme;
    return Row(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundImage: imageUrl != null ? NetworkImage(imageUrl!) : null,
          child: imageUrl == null ? const Icon(Icons.person) : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hello,', style: theme.labelMedium),
              Text(
                '$username!',
                style: theme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.primary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        IconButton(
          icon: Image.asset(
            'assets/images/icon_notification.png',
            width: 24,
            height: 24,
          ),
          onPressed: onBellTap,
          tooltip: 'Notifications',
        ),
      ],
    );
  }
}
