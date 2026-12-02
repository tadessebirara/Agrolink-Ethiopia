import 'package:flutter/material.dart';

import 'package:mobile_app/core/constants/app_colors.dart';

class WelcomeSection extends StatelessWidget {
  final String name;
  final String? location;
  final VoidCallback? onNotificationsPressed;

  const WelcomeSection({
    super.key,
    required this.name,
    this.location,
    this.onNotificationsPressed,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      CircleAvatar(
        backgroundColor: AppColors.primaryLight,
        foregroundColor: AppColors.primary,
        child: Text(
          name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase(),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Welcome back,', style: Theme.of(context).textTheme.bodySmall),
            Text(
              name.trim().isEmpty ? 'AgroLink member' : name.trim(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            if (location?.trim().isNotEmpty ?? false)
              Text(
                location!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
              ),
          ],
        ),
      ),
      if (onNotificationsPressed != null)
        IconButton(
          tooltip: 'Notifications',
          onPressed: onNotificationsPressed,
          icon: const Icon(Icons.notifications_none_rounded),
        ),
    ],
  );
}
