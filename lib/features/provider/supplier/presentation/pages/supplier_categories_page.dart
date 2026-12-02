import 'package:flutter/material.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import '../../data/demo_suppliers.dart';
import '../../models/supplier_category.dart';
import '../widgets/supplier_category_card.dart';

class SupplierCategoriesPage extends StatelessWidget {
  final ValueChanged<SupplierCategory> onCategorySelected;

  const SupplierCategoriesPage({super.key, required this.onCategorySelected});

  @override
  Widget build(BuildContext context) {
    final categories = SupplierCategory.values;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Supplier Categories'),
        backgroundColor: AppColors.surface,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Introduction
            Text(
              'Find Agricultural Inputs',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Explore suppliers based on the agricultural products '
              'and materials you need for your farm.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 24),

            // Category section
            Text(
              'Explore Categories',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),

            // Category grid
            LayoutBuilder(
              builder: (context, constraints) {
                final crossAxisCount = constraints.maxWidth >= 600 ? 3 : 2;

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: categories.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.95,
                  ),
                  itemBuilder: (context, index) {
                    final category = categories[index];

                    final supplierCount = DemoSuppliers.getByCategory(
                      category,
                    ).length;

                    return SupplierCategoryCard(
                      category: category,
                      supplierCount: supplierCount,
                      onTap: () => onCategorySelected(category),
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 20),

            // Information note
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, color: AppColors.primaryDark),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Suppliers may offer products across multiple '
                      'categories. Explore different categories to '
                      'find the inputs you need.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.primaryDark,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
