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
      Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.primary.withValues(alpha: .2),
            width: 1.5,
          ),
        ),
        child: CircleAvatar(
          radius: 23,
          backgroundColor: AppColors.primaryLight,
          foregroundColor: AppColors.primaryDark,
          child: Text(
            name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase(),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'WELCOME BACK',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.primary,
                letterSpacing: 1.15,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              name.trim().isEmpty ? 'AgroLink member' : name.trim(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -.25,
              ),
            ),
            if (location?.trim().isNotEmpty ?? false)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    size: 13,
                    color: AppColors.accent,
                  ),
                  const SizedBox(width: 2),
                  Flexible(
                    child: Text(
                      location!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
      if (onNotificationsPressed != null)
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: AppColors.border),
          ),
          child: IconButton(
            tooltip: 'Notifications',
            onPressed: onNotificationsPressed,
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.primaryDark,
            ),
          ),
        ),
    ],
  );
}
