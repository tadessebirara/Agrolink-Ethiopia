import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/core/constants/app_dimensions.dart';
import 'package:mobile_app/models/user.dart';
import 'package:mobile_app/models/user_role.dart';
import 'package:mobile_app/shared/data/demo_users.dart';
import 'package:mobile_app/features/authentication/data/auth_provider.dart';

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  final Set<String> _readIds = {};

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final authState = ref.watch(authProvider);
    final user = authState.currentUser;
    final notifications = _getDemoNotifications(user);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        actions: [
          if (notifications.any((n) => !n.isRead && !_readIds.contains(n.id)))
            TextButton(
              onPressed: () => _markAllAsRead(notifications),
              child: const Text(
                'Mark all read',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: notifications.isEmpty
            ? _buildEmptyState(context)
            : ListView.builder(
                padding: const EdgeInsets.all(AppDimensions.spacing16),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final notification = notifications[index];
                  return _buildNotificationTile(
                    context,
                    notification,
                    notification.isRead || _readIds.contains(notification.id),
                  );
                },
              ),
      ),
    );
  }

  List<_Notification> _getDemoNotifications(User? user) {
    if (user == null) return [];

    final now = DateTime.now();
    return [
      _Notification(
        id: 'notif_1',
        title: 'New message from Dr. Abebe Mekonnen',
        body: 'I\'ve reviewed your question about maize yellowing...',
        time: now.subtract(const Duration(minutes: 15)),
        type: NotificationType.message,
        isRead: false,
        senderId: 'EXP001',
        senderName: 'Dr. Abebe Mekonnen',
        senderRole: UserRole.expert,
      ),
      _Notification(
        id: 'notif_2',
        title: 'Order #ORD-2024-001 confirmed',
        body:
            'Your order for 50kg Urea fertilizer has been confirmed by Ethio Agri Inputs.',
        time: now.subtract(const Duration(hours: 2)),
        type: NotificationType.order,
        isRead: false,
        senderId: 'SUP001',
        senderName: 'Ethio Agri Inputs',
        senderRole: UserRole.supplier,
      ),
      _Notification(
        id: 'notif_3',
        title: 'New consultation request',
        body:
            'Mekdes Alemu requested a video consultation for coffee disease management.',
        time: now.subtract(const Duration(hours: 5)),
        type: NotificationType.consultation,
        isRead: true,
        senderId: 'FAR002',
        senderName: 'Mekdes Alemu',
        senderRole: UserRole.farmer,
      ),
      _Notification(
        id: 'notif_4',
        title: 'Price alert: Teff',
        body: 'Teff price increased by 3% in Addis Ababa market this week.',
        time: now.subtract(const Duration(days: 1)),
        type: NotificationType.priceAlert,
        isRead: true,
      ),
      _Notification(
        id: 'notif_5',
        title: 'Weather warning for Bahir Dar',
        body:
            'Heavy rainfall expected tomorrow. Protect your crops and harvest.',
        time: now.subtract(const Duration(days: 2)),
        type: NotificationType.weather,
        isRead: true,
      ),
      _Notification(
        id: 'notif_6',
        title: 'Welcome to AgroLink!',
        body:
            'Start exploring the marketplace, connect with experts, and grow your network.',
        time: now.subtract(const Duration(days: 7)),
        type: NotificationType.system,
        isRead: true,
      ),
    ];
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacing32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                size: 40,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppDimensions.spacing20),
            Text(
              'No notifications yet',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppDimensions.spacing8),
            Text(
              'You\'ll see updates about messages, orders, and more here.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationTile(
    BuildContext context,
    _Notification notification,
    bool isRead,
  ) {
    final color = _getNotificationColor(notification.type);

    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.spacing12),
      decoration: BoxDecoration(
        color: isRead
            ? AppColors.surface
            : AppColors.primaryLight.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(AppDimensions.radius12),
        border: Border.all(
          color: isRead ? AppColors.border : color.withValues(alpha: 0.3),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppDimensions.radius12),
          onTap: () => _handleNotificationTap(context, notification),
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.spacing16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppDimensions.radius10),
                  ),
                  child: Icon(
                    _getNotificationIcon(notification.type),
                    color: color,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppDimensions.spacing12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(
                                    fontWeight: isRead
                                        ? FontWeight.w500
                                        : FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                            ),
                          ),
                          if (!isRead)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.spacing4),
                      Text(
                        notification.body,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppDimensions.spacing6),
                      Row(
                        children: [
                          Text(
                            _formatTime(notification.time),
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                          if (notification.senderName != null) ...[
                            const SizedBox(width: AppDimensions.spacing8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimensions.spacing6,
                                vertical: AppDimensions.spacing2,
                              ),
                              decoration: BoxDecoration(
                                color: notification.senderRole!.lightColor,
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.radius6,
                                ),
                              ),
                              child: Text(
                                notification.senderName!,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: notification.senderRole!.color,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getNotificationColor(NotificationType type) {
    switch (type) {
      case NotificationType.message:
        return AppColors.primary;
      case NotificationType.order:
        return const Color(0xFFE69A24);
      case NotificationType.consultation:
        return const Color(0xFF8B65B5);
      case NotificationType.priceAlert:
        return const Color(0xFF2878B5);
      case NotificationType.weather:
        return const Color(0xFFD64545);
      case NotificationType.system:
        return AppColors.textSecondary;
    }
  }

  IconData _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.message:
        return Icons.chat_rounded;
      case NotificationType.order:
        return Icons.receipt_rounded;
      case NotificationType.consultation:
        return Icons.video_call_rounded;
      case NotificationType.priceAlert:
        return Icons.trending_up_rounded;
      case NotificationType.weather:
        return Icons.cloud_rounded;
      case NotificationType.system:
        return Icons.info_rounded;
    }
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${time.day}/${time.month}/${time.year}';
  }

  void _handleNotificationTap(
    BuildContext context,
    _Notification notification,
  ) {
    setState(() => _readIds.add(notification.id));
    final sender = notification.senderId == null
        ? null
        : DemoUsers.getById(notification.senderId!);
    final details = switch (notification.type) {
      NotificationType.message =>
        sender == null
            ? 'This sample message notification is not linked to a conversation.'
            : 'Demo message update from ${sender.fullName}. Open Messages to browse the local sample conversations.',
      NotificationType.order =>
        'This sample order update is for demonstration only. No real order or delivery was created.',
      NotificationType.consultation =>
        'This sample consultation update is for demonstration only. Review consultation requests in your role workspace.',
      NotificationType.priceAlert =>
        'This sample price alert is illustrative and is not a live market quote.',
      NotificationType.weather =>
        'This sample weather notice is illustrative and is not a live forecast.',
      NotificationType.system =>
        'Welcome to the AgroLink local demo. Explore the tabs for your role.',
    };
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(notification.title),
        content: Text('${notification.body}\n\n$details'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _markAllAsRead(List<_Notification> notifications) {
    setState(() => _readIds.addAll(notifications.map((item) => item.id)));
  }
}

enum NotificationType {
  message,
  order,
  consultation,
  priceAlert,
  weather,
  system,
}

class _Notification {
  final String id;
  final String title;
  final String body;
  final DateTime time;
  final NotificationType type;
  final bool isRead;
  final String? senderId;
  final String? senderName;
  final UserRole? senderRole;

  const _Notification({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.type,
    required this.isRead,
    this.senderId,
    this.senderName,
    this.senderRole,
  });
}
