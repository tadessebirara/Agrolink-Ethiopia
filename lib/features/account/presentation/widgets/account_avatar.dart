import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../models/user.dart';

/// Role-colored avatar with a readable initials fallback for demo accounts.
class AccountAvatar extends StatelessWidget {
  final User user;
  final double radius;

  const AccountAvatar({super.key, required this.user, this.radius = 24});

  String get _initials {
    final parts = user.fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = user.profileImageUrl;
    return CircleAvatar(
      radius: radius,
      backgroundColor: user.role.color.withValues(alpha: 0.14),
      foregroundColor: user.role.color,
      backgroundImage: imageUrl == null || imageUrl.isEmpty
          ? null
          : NetworkImage(imageUrl),
      onBackgroundImageError: imageUrl == null || imageUrl.isEmpty
          ? null
          : (_, _) {},
      child: imageUrl == null || imageUrl.isEmpty
          ? Text(
              _initials,
              style: TextStyle(
                fontSize: radius * 0.65,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryDark,
              ),
            )
          : null,
    );
  }
}
