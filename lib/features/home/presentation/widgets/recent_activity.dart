import 'package:flutter/material.dart';

import 'package:mobile_app/core/constants/app_colors.dart';

class RecentActivity extends StatelessWidget {
  final String title;
  final String description;
  final DateTime occurredAt;
  final IconData icon;
  final Color color;

  const RecentActivity({
    super.key,
    required this.title,
    required this.description,
    required this.occurredAt,
    required this.icon,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: CircleAvatar(
      backgroundColor: color.withValues(alpha: 0.12),
      foregroundColor: color,
      child: Icon(icon),
    ),
    title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
    subtitle: Text(
      '$description · ${_dateLabel(occurredAt)}',
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(color: AppColors.textSecondary),
    ),
  );

  String _dateLabel(DateTime date) {
    final localDate = date.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final activityDay = DateTime(
      localDate.year,
      localDate.month,
      localDate.day,
    );
    if (activityDay == today) {
      return 'Today';
    }
    if (activityDay == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    }
    return '${localDate.day}/${localDate.month}/${localDate.year}';
  }
}
