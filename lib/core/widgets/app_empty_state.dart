import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/services/agri_images.dart';
import '../widgets/agri_image.dart';

class AppEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? imageUrl;
  final double imageSize;

  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.imageUrl,
    this.imageSize = 160,
  });

  @override
  Widget build(BuildContext context) {
    final imageToUse = imageUrl ?? AgriImages.getEmptyState(0);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacing24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AgriImage(
              imageUrl: imageToUse,
              width: imageSize,
              height: imageSize,
              fit: BoxFit.cover,
              borderRadius: BorderRadius.circular(AppDimensions.radius20),
              memCacheWidth: (imageSize * 2).round(),
              memCacheHeight: (imageSize * 2).round(),
            ),
            const SizedBox(height: AppDimensions.spacing16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
            ),
            const SizedBox(height: AppDimensions.spacing8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppDimensions.spacing20),
              OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

// Specialized empty states for different contexts

class FarmerEmptyState extends StatelessWidget {
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const FarmerEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: Icons.agriculture_outlined,
      title: title,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
      imageUrl: AgriImages.getFarmerCrop(0),
    );
  }
}

class SupplierEmptyState extends StatelessWidget {
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SupplierEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: Icons.storefront_outlined,
      title: title,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
      imageUrl: AgriImages.getSupplierTool(0),
    );
  }
}

class ExpertEmptyState extends StatelessWidget {
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const ExpertEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: Icons.science_outlined,
      title: title,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
      imageUrl: AgriImages.getExpertConsultation(0),
    );
  }
}

class BuyerEmptyState extends StatelessWidget {
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const BuyerEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: Icons.shopping_basket_outlined,
      title: title,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
      imageUrl: AgriImages.getBuyerProduce(0),
    );
  }
}

class TraderEmptyState extends StatelessWidget {
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const TraderEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: Icons.local_shipping_outlined,
      title: title,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
      imageUrl: AgriImages.getTraderMarket(0),
    );
  }
}

class AgentEmptyState extends StatelessWidget {
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const AgentEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: Icons.support_agent_outlined,
      title: title,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
      imageUrl: AgriImages.getAgentAssistance(0),
    );
  }
}

class GenericEmptyState extends StatelessWidget {
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const GenericEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: Icons.eco_outlined,
      title: title,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
      imageUrl: AgriImages.getBackground(0),
    );
  }
}