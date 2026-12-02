import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/features/agent/theme/agent_colors.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/features/agent/farmers/models/agent_farmer.dart';
import 'package:mobile_app/features/agent/farmers/presentation/providers/agent_farmer_provider.dart';
import 'package:mobile_app/features/authentication/data/auth_provider.dart';
import 'package:mobile_app/features/marketplace/models/farmer_product.dart';
import 'package:mobile_app/features/marketplace/models/product_category.dart';
import 'package:mobile_app/features/marketplace/presentation/providers/marketplace_order_provider.dart';
import 'package:mobile_app/features/marketplace/presentation/providers/product_provider.dart';
import 'package:mobile_app/features/marketplace/presentation/widgets/product_card.dart';

class AgentMarketRequestPage extends ConsumerStatefulWidget {
  final String? initialFarmerId;

  const AgentMarketRequestPage({super.key, this.initialFarmerId});

  @override
  ConsumerState<AgentMarketRequestPage> createState() =>
      _AgentMarketRequestPageState();
}

class _AgentMarketRequestPageState
    extends ConsumerState<AgentMarketRequestPage> {
  final _search = TextEditingController();
  String _query = '';
  String? _farmerId;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _farmerId = widget.initialFarmerId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final agent = ref.read(currentUserProvider);
      if (agent?.role.isAgent ?? false) {
        ref.read(agentFarmersProvider.notifier).loadAssigned(agent!.id);
      }
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final agent = ref.watch(currentUserProvider);
    final farmerState = ref.watch(agentFarmersProvider);
    final products = ref.watch(productProvider);
    final farmers = farmerState.farmers;
    if (agent == null || !agent.role.isAgent) {
      return const Scaffold(
        body: Center(child: Text('Sign in with an agent account to continue.')),
      );
    }
    if (_farmerId == null && farmers.isNotEmpty) _farmerId = farmers.first.id;
    final selectedFarmer = farmers.where((f) => f.id == _farmerId).firstOrNull;
    final query = _query.toLowerCase();
    final filtered = products.products.where((product) {
      return query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.category.label.toLowerCase().contains(query) ||
          product.location.toLowerCase().contains(query) ||
          product.farmerName.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: AgentColors.background,
      appBar: AppBar(title: const Text('Find products for a farmer')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Choose who you are helping',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue:
                        farmers.any((farmer) => farmer.id == _farmerId)
                        ? _farmerId
                        : null,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.person_outline),
                      hintText: 'Select an assigned farmer',
                    ),
                    items: farmers
                        .map(
                          (farmer) => DropdownMenuItem(
                            value: farmer.id,
                            child: Text(farmer.fullName),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _farmerId = value),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _search,
                    onChanged: (value) => setState(() => _query = value.trim()),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search products or locations',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _search.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: farmerState.isLoading && farmers.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : farmers.isEmpty
                  ? const _RequestEmptyState(
                      title: 'Add a farmer first',
                      message:
                          'Register and assign a farmer before creating a request for them.',
                    )
                  : products.isLoading && products.products.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : filtered.isEmpty
                  ? const _RequestEmptyState(
                      title: 'No matching products',
                      message: 'Try another search or clear the search field.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final product = filtered[index];
                        return Stack(
                          children: [
                            ProductCard(
                              product: product,
                              onTap: () {
                                if (selectedFarmer == null ||
                                    _loading ||
                                    product.farmerId == selectedFarmer.id ||
                                    product.availability ==
                                        ProductAvailability.outOfStock) {
                                  return;
                                }
                                _request(product, selectedFarmer);
                              },
                            ),
                            Positioned(
                              right: 12,
                              bottom: 8,
                              child: IgnorePointer(
                                child: Text(
                                  product.availability ==
                                          ProductAvailability.outOfStock
                                      ? 'Out of stock'
                                      : selectedFarmer?.id == product.farmerId
                                      ? 'Farmer’s own listing'
                                      : 'Tap to request',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color:
                                            product.availability ==
                                                    ProductAvailability
                                                        .outOfStock ||
                                                selectedFarmer?.id ==
                                                    product.farmerId
                                            ? AppColors.textSecondary
                                            : AppColors.primary,
                                      ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _request(FarmerProduct product, AgentFarmer farmer) async {
    final quantity = await showDialog<double>(
      context: context,
      builder: (_) => _AssistedRequestDialog(product: product, farmer: farmer),
    );
    if (quantity == null || !mounted) return;
    setState(() => _loading = true);
    try {
      await ref
          .read(marketplaceOrdersProvider.notifier)
          .createRequest(
            product: product,
            buyerId: farmer.id,
            buyerName: farmer.fullName,
            quantity: quantity,
            assistedByAgentId: ref.read(currentUserProvider)?.id,
            farmerApprovalAt: DateTime.now(),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Request sent for ${farmer.fullName}.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not send request: $error')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
}

class _AssistedRequestDialog extends StatefulWidget {
  final FarmerProduct product;
  final AgentFarmer farmer;

  const _AssistedRequestDialog({required this.product, required this.farmer});

  @override
  State<_AssistedRequestDialog> createState() => _AssistedRequestDialogState();
}

class _AssistedRequestDialogState extends State<_AssistedRequestDialog> {
  final _formKey = GlobalKey<FormState>();
  final _quantity = TextEditingController(text: '1');
  bool _consent = false;

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Confirm farmer request'),
    content: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${widget.product.name} for ${widget.farmer.fullName}'),
          const SizedBox(height: 12),
          TextFormField(
            controller: _quantity,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Quantity (${widget.product.unit})',
            ),
            validator: (value) {
              final number = double.tryParse(value?.trim() ?? '');
              if (number == null || number <= 0) {
                return 'Enter a valid quantity.';
              }
              if (number > widget.product.quantity) {
                return 'Only ${widget.product.quantity} ${widget.product.unit} available.';
              }
              return null;
            },
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _consent,
            onChanged: (value) => setState(() => _consent = value ?? false),
            title: const Text('Farmer approved this request'),
          ),
          const Text(
            'No payment is taken in this app.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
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
          if (!_consent) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Confirm the farmer’s approval first.'),
              ),
            );
            return;
          }
          Navigator.pop(context, double.parse(_quantity.text.trim()));
        },
        child: const Text('Send request'),
      ),
    ],
  );
}

class _RequestEmptyState extends StatelessWidget {
  final String title;
  final String message;

  const _RequestEmptyState({required this.title, required this.message});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.storefront_outlined,
            size: 44,
            color: AppColors.primary,
          ),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}
