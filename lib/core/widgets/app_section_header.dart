import 'package:flutter/material.dart';

import '../../core/constants/app_dimensions.dart';

class AppSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const AppSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            ?subtitle == null
                ? null
                : const SizedBox(height: AppDimensions.spacing4),
            ?subtitle == null
                ? null
                : Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium),
          ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}
