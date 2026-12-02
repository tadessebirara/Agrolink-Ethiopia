import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/features/authentication/data/auth_provider.dart';
import 'package:mobile_app/features/marketplace/presentation/pages/marketplace_orders_page.dart';
import 'package:mobile_app/features/marketplace/presentation/pages/products_page.dart';
import 'package:mobile_app/features/marketplace/presentation/providers/marketplace_order_provider.dart';
import 'package:mobile_app/features/marketplace/presentation/providers/product_provider.dart';
import 'package:mobile_app/features/marketplace/presentation/widgets/product_card.dart';
import 'package:mobile_app/features/marketplace/presentation/pages/product_details_page.dart';

class BuyerHomePage extends ConsumerWidget {
  const BuyerHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final products = ref.watch(productProvider).products;
    final orders = ref
        .watch(marketplaceOrdersProvider)
        .orders
        .where((order) => order.buyerId == user?.id)
        .toList();
    final recentProducts = products.take(3).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            Text(
              'Welcome${user == null ? '' : ', ${user.fullName.split(' ').first}'}',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 5),
            const Text(
              'Find local produce and keep your supplier requests organized.',
              style: TextStyle(color: AppColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 16),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    label: 'Available listings',
                    value: '${products.length}',
                    icon: Icons.storefront_outlined,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricCard(
                    label: 'My requests',
                    value: '${orders.length}',
                    icon: Icons.receipt_long_outlined,
                    color: AppColors.info,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Recent products',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const ProductsPage(),
                    ),
                  ),
                  child: const Text('Browse all'),
                ),
              ],
            ),
            if (recentProducts.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text('No listings are available right now.'),
              )
            else
              ...recentProducts.map(
                (product) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ProductCard(
                    product: product,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => ProductDetailsPage(product: product),
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) =>
                      const MarketplaceOrdersPage(view: OrdersView.buyer),
                ),
              ),
              icon: const Icon(Icons.receipt_long_outlined),
              label: const Text('Track my requests'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 10),
          Text(value, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 3),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    ),
  );
}
