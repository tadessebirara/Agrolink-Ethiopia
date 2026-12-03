import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import 'package:mobile_app/models/user.dart';
import 'package:mobile_app/models/user_role.dart';
import 'package:mobile_app/features/authentication/data/auth_provider.dart';

class FarmerAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final String title;
  final ValueChanged<String> onAccountAction;
  final User? user;

  const FarmerAppBar({
    super.key,
    required this.title,
    required this.onAccountAction,
    this.user,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final currentUser = user ?? authState.currentUser;
    final color = currentUser?.role.color ?? AppColors.primary;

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
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ],
      ),
      actions: [
        _AccountMenuButton(
          onAccountAction: onAccountAction,
          user: currentUser,
          color: color,
        ),
        const SizedBox(width: AppDimensions.spacing8),
      ],
    );
  }
}

class _AccountMenuButton extends StatefulWidget {
  final ValueChanged<String> onAccountAction;
  final User? user;
  final Color color;

  const _AccountMenuButton({
    required this.onAccountAction,
    this.user,
    required this.color,
  });

  @override
  State<_AccountMenuButton> createState() => _AccountMenuButtonState();
}

class _AccountMenuButtonState extends State<_AccountMenuButton> {
  final GlobalKey _accountButtonKey = GlobalKey();

  Future<void> _showAccountMenu() async {
    final buttonContext = _accountButtonKey.currentContext;

    if (buttonContext == null) return;

    final buttonObject = buttonContext.findRenderObject();

    if (buttonObject is! RenderBox) return;

    final overlay = Overlay.of(context);
    final overlayObject = overlay.context.findRenderObject();

    if (overlayObject is! RenderBox) return;

    final topLeft = buttonObject.localToGlobal(
      Offset.zero,
      ancestor: overlayObject,
    );

    final bottomRight = buttonObject.localToGlobal(
      buttonObject.size.bottomRight(Offset.zero),
      ancestor: overlayObject,
    );

    final buttonRect = Rect.fromPoints(topLeft, bottomRight);

    final position = RelativeRect.fromLTRB(
      buttonRect.left,
      buttonRect.bottom,
      overlayObject.size.width - buttonRect.right,
      overlayObject.size.height - buttonRect.bottom,
    );

    final user = widget.user;
    final isFarmer = user?.role == UserRole.farmer;
    final isAgent = user?.role == UserRole.agent;
    final isSupplier = user?.role == UserRole.supplier;
    final isTrader = user?.role == UserRole.trader;
    final isExpert = user?.role == UserRole.expert;
    final isBuyer = user?.role == UserRole.buyer;

    final selectedAction = await showMenu<String>(
      context: context,
      position: position,
      constraints: const BoxConstraints(minWidth: 250, maxWidth: 280),
      elevation: 8,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      items: [
        _menuItem('profile', Icons.person_outline, 'My Profile'),
        if (isFarmer)
          _menuItem('farm', Icons.agriculture_outlined, 'Farm Information'),
        if (isAgent) _menuItem('farmers', Icons.people_outline, 'My Farmers'),
        if (isSupplier)
          _menuItem('inventory', Icons.inventory_2_outlined, 'Inventory'),
        if (isTrader)
          _menuItem('trades', Icons.swap_horiz_outlined, 'My Trades'),
        if (isExpert)
          _menuItem(
            'consultations',
            Icons.video_call_outlined,
            'Consultations',
          ),
        if (isBuyer) _menuItem('orders', Icons.receipt_outlined, 'My Orders'),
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
            color: isDestructive ? AppColors.error : widget.color,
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
    final user = widget.user;

    return IconButton(
      key: _accountButtonKey,
      tooltip: 'Account',
      onPressed: _showAccountMenu,
      icon: CircleAvatar(
        radius: 17,
        backgroundColor: widget.color.withValues(alpha: 0.15),
        backgroundImage: user?.profileImageUrl != null
            ? NetworkImage(user!.profileImageUrl!)
            : null,
        child: user?.profileImageUrl == null
            ? Icon(user?.role.icon ?? Icons.person_outline, color: widget.color)
            : null,
      ),
    );
  }
}
