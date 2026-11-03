import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../models/farmer_product.dart';
import '../../models/product_category.dart';

class ProductDetailsPage extends StatelessWidget {
  final FarmerProduct product;

  const ProductDetailsPage({super.key, required this.product});

  void _showContactMessage(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Contact functionality will be connected in a later phase.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 190,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.agriculture_outlined,
                color: AppColors.primary,
                size: 72,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              product.name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              product.category.label,
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            _DetailRow(
              label: 'Price per unit',
              value:
                  'ETB ${product.pricePerUnit.toStringAsFixed(0)} / ${product.unit}',
            ),
            _DetailRow(
              label: 'Quantity',
              value: '${product.quantity} ${product.unit}',
            ),
            _DetailRow(
              label: 'Availability',
              value: product.availability.label,
            ),
            _DetailRow(label: 'Location', value: product.location),
            _DetailRow(label: 'Farmer', value: product.farmerName),
            const SizedBox(height: 20),
            Text(
              'Product Description',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              product.description.isEmpty
                  ? 'No description provided.'
                  : product.description,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(height: 1.6),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showContactMessage(context),
                icon: const Icon(Icons.phone_outlined),
                label: const Text('Contact Farmer'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
