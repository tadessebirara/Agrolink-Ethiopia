import 'package:flutter/material.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/core/services/agri_images.dart';
import 'package:mobile_app/core/widgets/agri_image.dart';
import '../../models/farmer_product.dart';
import '../../models/product_category.dart';

class ProductCard extends StatelessWidget {
  final FarmerProduct product;
  final VoidCallback onTap;

  const ProductCard({super.key, required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final imageUrl = _getProductImageUrl(product);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AgriProductImage(
                imageUrl: imageUrl,
                size: 88,
                borderRadius: BorderRadius.circular(12),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      product.category.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${product.quantity} ${product.unit} available',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${product.location} · ${product.farmerName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'ETB ${product.pricePerUnit.toStringAsFixed(0)} / ${product.unit}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        _AvailabilityLabel(availability: product.availability),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getProductImageUrl(FarmerProduct product) {
    // Use product's own image if available
    if (product.imageUrl != null && product.imageUrl!.isNotEmpty) {
      return product.imageUrl!;
    }
    // Otherwise use category-appropriate stock image
    // Use product ID hash for consistent image selection
    final index = product.id.hashCode.abs();
    switch (product.category) {
      case ProductCategory.cereals:
      case ProductCategory.coffee:
      case ProductCategory.oilseeds:
        return AgriImages.getFarmerCrop(index);
      case ProductCategory.pulses:
      case ProductCategory.spices:
      case ProductCategory.honey:
        return AgriImages.getFarmerSeed(index);
      case ProductCategory.vegetables:
        return AgriImages.getFarmerVegetable(index);
      case ProductCategory.fruits:
        return AgriImages.getFarmerFruit(index);
      case ProductCategory.livestock:
      case ProductCategory.dairy:
      case ProductCategory.poultry:
        return AgriImages.getFarmerLivestock(index);
      default:
        return AgriImages.getFarmerCrop(index);
    }
  }
}

class _AvailabilityLabel extends StatelessWidget {
  final ProductAvailability availability;

  const _AvailabilityLabel({required this.availability});

  @override
  Widget build(BuildContext context) {
    final isAvailable = availability == ProductAvailability.available;

    final isLimited = availability == ProductAvailability.limited;

    final Color color = isAvailable
        ? AppColors.success
        : isLimited
        ? AppColors.warning
        : AppColors.error;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        availability.label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
