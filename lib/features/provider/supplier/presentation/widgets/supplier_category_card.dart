import 'package:flutter/material.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import '../../models/supplier_category.dart';

class SupplierCategoryCard extends StatelessWidget {
  final SupplierCategory category;
  final int supplierCount;
  final VoidCallback onTap;

  const SupplierCategoryCard({
    super.key,
    required this.category,
    required this.supplierCount,
    required this.onTap,
  });

  IconData get _categoryIcon {
    switch (category) {
      case SupplierCategory.seedsAndSeedlings:
        return Icons.grass_outlined;

      case SupplierCategory.fertilizers:
        return Icons.eco_outlined;

      case SupplierCategory.agrochemicals:
        return Icons.science_outlined;

      case SupplierCategory.agriculturalMachinery:
        return Icons.agriculture_outlined;

      case SupplierCategory.irrigationMaterials:
        return Icons.water_drop_outlined;

      case SupplierCategory.animalFeed:
        return Icons.pets_outlined;

      case SupplierCategory.veterinaryInputs:
        return Icons.medical_services_outlined;

      case SupplierCategory.other:
        return Icons.category_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_categoryIcon, color: AppColors.primary, size: 26),
              ),

              const Spacer(),

              Text(
                category.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),

              const SizedBox(height: 6),

              Text(
                '$supplierCount ${supplierCount == 1 ? 'supplier' : 'suppliers'}',
                style: Theme.of(context).textTheme.bodySmall,
              ),

              const SizedBox(height: 10),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Explore',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 5),
                  const Icon(
                    Icons.arrow_forward,
                    size: 16,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
