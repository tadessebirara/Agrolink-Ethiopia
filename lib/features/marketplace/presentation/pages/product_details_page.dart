import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/features/authentication/data/auth_provider.dart';
import 'package:mobile_app/features/marketplace/presentation/providers/marketplace_order_provider.dart';
import '../../models/farmer_product.dart';
import '../../models/product_category.dart';

class ProductDetailsPage extends ConsumerWidget {
  final FarmerProduct product;

  const ProductDetailsPage({super.key, required this.product});

  Future<void> _requestPurchase(BuildContext context, WidgetRef ref) async {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      _showMessage(
        context,
        'Sign in with a demo account to request a product.',
      );
      return;
    }
    if (!user.role.canTrade) {
      _showMessage(
        context,
        'This demo account cannot create purchase requests.',
      );
      return;
    }

    final quantity = await showDialog<double>(
      context: context,
      builder: (_) => _RequestQuantityDialog(product: product),
    );
    if (quantity == null || !context.mounted) return;

    try {
      await ref
          .read(marketplaceOrdersProvider.notifier)
          .createRequest(
            product: product,
            buyerId: user.id,
            buyerName: user.fullName,
            quantity: quantity,
          );
      if (context.mounted) {
        _showMessage(context, 'Demo request sent to ${product.farmerName}.');
      }
    } catch (error) {
      if (context.mounted) _showMessage(context, error.toString());
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                onPressed: () => _requestPurchase(context, ref),
                icon: const Icon(Icons.shopping_bag_outlined),
                label: const Text('Request to buy · Demo'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestQuantityDialog extends StatefulWidget {
  final FarmerProduct product;

  const _RequestQuantityDialog({required this.product});

  @override
  State<_RequestQuantityDialog> createState() => _RequestQuantityDialogState();
}

class _RequestQuantityDialogState extends State<_RequestQuantityDialog> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController(text: '1');

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Request this product'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Available: ${widget.product.quantity} ${widget.product.unit}',
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _quantityController,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Quantity (${widget.product.unit})',
              ),
              validator: (value) {
                final quantity = double.tryParse(value?.trim() ?? '');
                if (quantity == null || quantity <= 0) {
                  return 'Enter a quantity greater than zero.';
                }
                if (quantity > widget.product.quantity) {
                  return 'Only ${widget.product.quantity} ${widget.product.unit} available.';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            const Text(
              'This creates a simulated request. No payment is taken.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              double.parse(_quantityController.text.trim()),
            );
          },
          child: const Text('Send request'),
        ),
      ],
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
