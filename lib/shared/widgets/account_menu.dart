import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class AccountMenu extends StatelessWidget {
  final ValueChanged<String> onSelected;

  const AccountMenu({super.key, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Account menu',
      onSelected: onSelected,
      icon: const CircleAvatar(
        radius: 20,
        backgroundColor: AppColors.primaryLight,
        child: Icon(Icons.person_outline, color: AppColors.primary),
      ),
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'profile', child: Text('My Profile')),
        PopupMenuItem(value: 'farm', child: Text('Farm Information')),
        PopupMenuItem(value: 'notifications', child: Text('Notifications')),
        PopupMenuItem(value: 'language', child: Text('Language')),
        PopupMenuItem(value: 'settings', child: Text('Settings')),
        PopupMenuItem(value: 'help', child: Text('Help and Support')),
        PopupMenuDivider(),
        PopupMenuItem(value: 'logout', child: Text('Logout')),
      ],
    );
  }
}
