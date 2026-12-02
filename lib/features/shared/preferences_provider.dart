import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Notification switches are kept in memory for the current demo session.
final demoNotificationPreferencesProvider = StateProvider<Map<String, bool>>(
  (ref) => const {
    'push': true,
    'messages': true,
    'orders': true,
    'expert_replies': true,
    'market_prices': false,
    'weather': true,
    'weekly_digest': false,
    'promotions': false,
  },
);
