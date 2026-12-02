import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/features/agent/theme/agent_colors.dart';
import 'package:mobile_app/features/agent/farmers/data/assisted_listing_records.dart';
import 'package:mobile_app/features/agent/farmers/models/agent_farmer.dart';
import 'package:mobile_app/features/agent/farmers/presentation/providers/agent_farmer_provider.dart';
import 'package:mobile_app/features/authentication/data/auth_provider.dart';
import 'package:mobile_app/features/marketplace/models/farmer_product.dart';
import 'package:mobile_app/features/marketplace/models/product_category.dart';
import 'package:mobile_app/features/marketplace/presentation/providers/product_provider.dart';

class AssistListingPage extends ConsumerStatefulWidget {
  final String? initialFarmerId;

  const AssistListingPage({super.key, this.initialFarmerId});

  @override
  ConsumerState<AssistListingPage> createState() => _AssistListingPageState();
}

class _AssistListingPageState extends ConsumerState<AssistListingPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _locationController = TextEditingController();
  String? _farmerId;
  ProductCategory _category = ProductCategory.cereals;
  String _unit = 'Quintal';
  bool _consentGiven = false;
  bool _saving = false;

  static const _units = ['Kg', 'Quintal', 'Ton', 'Piece', 'Crate'];

  @override
  void initState() {
    super.initState();
    _farmerId = widget.initialFarmerId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final agent = ref.read(currentUserProvider);
      if (agent != null && agent.role.isAgent) {
        ref.read(agentFarmersProvider.notifier).loadAssigned(agent.id);
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required.' : null;

  String? _positiveNumber(String? value) {
    final number = double.tryParse(value?.trim() ?? '');
    return number == null || number <= 0
        ? 'Enter a number greater than zero.'
        : null;
  }

  Future<void> _saveListing(List<AgentFarmer> farmers) async {
    if (!_formKey.currentState!.validate()) return;
    final agent = ref.read(currentUserProvider);
    final farmer = farmers.where((item) => item.id == _farmerId).firstOrNull;
    if (agent == null || !agent.role.isAgent || farmer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Choose a farmer assigned to your agent account.'),
        ),
      );
      return;
    }
    if (!_consentGiven) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Record the farmer’s consent before publishing.'),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    final now = DateTime.now();
    final product = FarmerProduct(
      id: 'PROD-${now.microsecondsSinceEpoch}',
      farmerId: farmer.id,
      farmerName: farmer.fullName,
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _category,
      quantity: double.parse(_quantityController.text.trim()),
      unit: _unit,
      pricePerUnit: double.parse(_priceController.text.trim()),
      location: _locationController.text.trim(),
      createdAt: now,
    );

    try {
      await ref.read(productProvider.notifier).createProduct(product);
      DemoAssistedListingRecords.records.insert(
        0,
        AssistedListingRecord(
          id: 'ASSIST-${now.microsecondsSinceEpoch}',
          agentId: agent.id,
          farmerId: farmer.id,
          productId: product.id,
          consentRecordedAt: now,
        ),
      );
      if (!mounted) return;
      setState(() {
        _saving = false;
        _consentGiven = false;
        _nameController.clear();
        _descriptionController.clear();
        _quantityController.clear();
        _priceController.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Demo listing published for ${farmer.fullName}.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not publish listing: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final state = ref.watch(agentFarmersProvider);
    final farmers = state.farmers;
    if (user == null || !user.role.isAgent) {
      return const Center(child: Text('Sign in with an agent demo account.'));
    }
    if (_farmerId == null && farmers.isNotEmpty) {
      _farmerId = farmers.first.id;
      _locationController.text = farmers.first.location;
    }

    return Scaffold(
      backgroundColor: AgentColors.background,
      body: SafeArea(
        child: state.isLoading && farmers.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : farmers.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(28),
                  child: Text(
                    'Register an assigned farmer first. You need the farmer’s consent before creating a listing on their behalf.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text(
                      'Assist with a listing',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'The farmer remains the listing owner. Confirm their approval before publishing on their behalf.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: farmers.any((item) => item.id == _farmerId)
                          ? _farmerId
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'Assigned farmer',
                      ),
                      items: farmers
                          .map(
                            (farmer) => DropdownMenuItem(
                              value: farmer.id,
                              child: Text(farmer.fullName),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        final farmer = farmers
                            .where((item) => item.id == value)
                            .firstOrNull;
                        setState(() {
                          _farmerId = value;
                          if (farmer != null) {
                            _locationController.text = farmer.location;
                          }
                        });
                      },
                      validator: (value) =>
                          value == null ? 'Select an assigned farmer.' : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Product name',
                      ),
                      validator: _required,
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<ProductCategory>(
                      initialValue: _category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: ProductCategory.values
                          .map(
                            (item) => DropdownMenuItem(
                              value: item,
                              child: Text(item.label),
                            ),
                          )
                          .toList(),
                      onChanged: (value) =>
                          setState(() => _category = value ?? _category),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _descriptionController,
                      minLines: 2,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _quantityController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Quantity',
                            ),
                            validator: _positiveNumber,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _unit,
                            decoration: const InputDecoration(
                              labelText: 'Unit',
                            ),
                            items: _units
                                .map(
                                  (item) => DropdownMenuItem(
                                    value: item,
                                    child: Text(item),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setState(() => _unit = value ?? _unit),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Price per unit (ETB)',
                      ),
                      validator: _positiveNumber,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _locationController,
                      decoration: const InputDecoration(
                        labelText: 'Listing location',
                      ),
                      validator: _required,
                    ),
                    CheckboxListTile(
                      value: _consentGiven,
                      onChanged: _saving
                          ? null
                          : (value) =>
                                setState(() => _consentGiven = value ?? false),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: const Text('Farmer approved this listing'),
                      subtitle: const Text(
                        'Consent is recorded with the assisted listing.',
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: _saving ? null : () => _saveListing(farmers),
                        icon: _saving
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.publish_outlined),
                        label: Text(
                          _saving ? 'Publishing…' : 'Publish demo listing',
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
