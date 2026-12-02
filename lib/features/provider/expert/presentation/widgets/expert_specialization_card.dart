import 'package:flutter/material.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import '../../models/expert_specialization.dart';

class ExpertSpecializationCard extends StatelessWidget {
  final ExpertSpecialization specialization;
  final int expertCount;
  final VoidCallback onTap;

  const ExpertSpecializationCard({
    super.key,
    required this.specialization,
    required this.expertCount,
    required this.onTap,
  });

  IconData get _specializationIcon {
    switch (specialization) {
      case ExpertSpecialization.cropProduction:
        return Icons.grass_outlined;
      case ExpertSpecialization.plantPathology:
        return Icons.local_florist_outlined;
      case ExpertSpecialization.soilScience:
        return Icons.landscape_outlined;
      case ExpertSpecialization.animalHealth:
        return Icons.pets_outlined;
      case ExpertSpecialization.animalProduction:
        return Icons.agriculture_outlined;
      case ExpertSpecialization.horticulture:
        return Icons.yard_outlined;
      case ExpertSpecialization.fruitProduction:
        return Icons.apple_outlined;
      case ExpertSpecialization.floriculture:
        return Icons.filter_vintage_outlined;
      case ExpertSpecialization.irrigation:
        return Icons.water_drop_outlined;
      case ExpertSpecialization.poultryProduction:
        return Icons.egg_outlined;
      case ExpertSpecialization.beekeeping:
        return Icons.hive_outlined;
      case ExpertSpecialization.agriculturalEngineering:
        return Icons.precision_manufacturing_outlined;
      case ExpertSpecialization.other:
        return Icons.category_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _specializationIcon,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                specialization.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                '$expertCount ${expertCount == 1 ? 'expert' : 'experts'}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
