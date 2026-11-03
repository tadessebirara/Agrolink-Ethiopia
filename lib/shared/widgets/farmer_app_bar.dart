import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';

class FarmerAppBar extends StatefulWidget implements PreferredSizeWidget {
  final String title;
  final ValueChanged<String> onAccountAction;

  const FarmerAppBar({
    super.key,
    required this.title,
    required this.onAccountAction,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  State<FarmerAppBar> createState() => _FarmerAppBarState();
}

class _FarmerAppBarState extends State<FarmerAppBar> {
  final GlobalKey _accountButtonKey = GlobalKey();

  Future<void> _showAccountMenu() async {
    final buttonContext = _accountButtonKey.currentContext;

    if (buttonContext == null) return;

    final buttonObject = buttonContext.findRenderObject();

    if (buttonObject is! RenderBox) return;

    final overlay = Overlay.of(context);
    final overlayObject = overlay.context.findRenderObject();

    if (overlayObject is! RenderBox) return;

    // Get the actual profile icon position on the screen.
    final topLeft = buttonObject.localToGlobal(
      Offset.zero,
      ancestor: overlayObject,
    );

    final bottomRight = buttonObject.localToGlobal(
      buttonObject.size.bottomRight(Offset.zero),
      ancestor: overlayObject,
    );

    final buttonRect = Rect.fromPoints(topLeft, bottomRight);

    // Position the menu directly below the profile icon.
    final position = RelativeRect.fromLTRB(
      buttonRect.left,
      buttonRect.bottom,
      overlayObject.size.width - buttonRect.right,
      overlayObject.size.height - buttonRect.bottom,
    );

    final selectedAction = await showMenu<String>(
      context: context,
      position: position,
      constraints: const BoxConstraints(minWidth: 250, maxWidth: 280),
      elevation: 8,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      items: [
        _menuItem('profile', Icons.person_outline, 'My Profile'),
        _menuItem('farm', Icons.agriculture_outlined, 'Farm Information'),
        _menuItem(
          'notifications',
          Icons.notifications_outlined,
          'Notifications',
        ),
        _menuItem('language', Icons.language, 'Language'),
        _menuItem('settings', Icons.settings_outlined, 'Settings'),
        _menuItem('help', Icons.help_outline, 'Help and Support'),
        const PopupMenuDivider(),
        _menuItem('logout', Icons.logout, 'Logout', isDestructive: true),
      ],
    );

    if (!mounted || selectedAction == null) return;

    widget.onAccountAction(selectedAction);
  }

  PopupMenuItem<String> _menuItem(
    String value,
    IconData icon,
    String title, {
    bool isDestructive = false,
  }) {
    return PopupMenuItem<String>(
      value: value,
      height: 48,
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: isDestructive ? AppColors.error : AppColors.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isDestructive ? AppColors.error : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      titleSpacing: AppDimensions.spacing16,
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(AppDimensions.radius8),
            ),
            child: const Icon(Icons.eco_outlined, color: AppColors.primary),
          ),
          const SizedBox(width: AppDimensions.spacing12),
          Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
      actions: [
        IconButton(
          key: _accountButtonKey,
          tooltip: 'Account',
          onPressed: _showAccountMenu,
          icon: const CircleAvatar(
            radius: 17,
            backgroundColor: AppColors.primaryLight,
            child: Icon(Icons.person_outline, color: AppColors.primary),
          ),
        ),
        const SizedBox(width: AppDimensions.spacing8),
      ],
    );
  }
}
