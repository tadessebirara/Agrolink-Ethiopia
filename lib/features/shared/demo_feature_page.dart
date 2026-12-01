import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../widgets/demo_banner.dart';

class DemoFeaturePage extends StatelessWidget {
  final String title;
  final IconData icon;
  final String description;

  const DemoFeaturePage({
    super.key,
    required this.title,
    required this.icon,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DemoBanner(),
              const SizedBox(height: AppDimensions.spacing24),
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(AppDimensions.radius20),
                  ),
                  child: Icon(icon, color: AppColors.primary, size: 40),
                ),
              ),
              const SizedBox(height: AppDimensions.spacing20),
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: AppDimensions.spacing8),
              Text(
                description,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppDimensions.spacing24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppDimensions.spacing16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimensions.radius12),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Text(
                  'This feature is part of the demo frontend and will be '
                  'connected to real data in a later backend integration phase.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
