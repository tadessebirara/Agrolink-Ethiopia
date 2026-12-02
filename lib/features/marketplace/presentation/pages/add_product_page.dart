import 'package:flutter/material.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/core/widgets/demo_banner.dart';
import 'package:mobile_app/core/widgets/primary_button.dart';
import '../../models/farmer_product.dart';
import '../../models/product_category.dart';

class AddProductPage extends StatefulWidget {
  final String sellerId;
  final String sellerName;
  final String sellerLocation;
  final ValueChanged<FarmerProduct> onSave;

  const AddProductPage({
    super.key,
    required this.sellerId,
    required this.sellerName,
    required this.sellerLocation,
    required this.onSave,
  });

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _locationController = TextEditingController();

  ProductCategory _selectedCategory = ProductCategory.cereals;
  String _selectedUnit = 'Kg';
  ProductAvailability _availability = ProductAvailability.available;

  final List<String> _units = [
    'Kg',
    'Quintal',
    'Ton',
    'Liter',
    'Piece',
    'Crate',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required.';
    }
    return null;
  }

  String? _numberValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required.';
    }

    final number = double.tryParse(value.trim());

    if (number == null || number <= 0) {
      return 'Enter a valid number greater than zero.';
    }

    return null;
  }

  void _saveProduct() {
    if (!_formKey.currentState!.validate()) return;

    final product = FarmerProduct(
      id: 'PROD-${DateTime.now().microsecondsSinceEpoch}',
      farmerId: widget.sellerId,
      farmerName: widget.sellerName,
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _selectedCategory,
      quantity: double.parse(_quantityController.text.trim()),
      unit: _selectedUnit,
      pricePerUnit: double.parse(_priceController.text.trim()),
      location: _locationController.text.trim().isEmpty
          ? widget.sellerLocation
          : _locationController.text.trim(),
      availability: _availability,
      createdAt: DateTime.now(),
    );

    widget.onSave(product);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Product')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DemoBanner(),
              const SizedBox(height: 16),
              Text(
                'Product Information',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                'Provide accurate information about your agricultural product.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),

              _buildLabel('Product Name'),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  hintText: 'e.g. White Teff',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 18),

              _buildLabel('Category'),
              DropdownButtonFormField<ProductCategory>(
                initialValue: _selectedCategory,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: ProductCategory.values.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category.label),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedCategory = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 18),

              _buildLabel('Description'),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Describe your product...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 18),

              _buildLabel('Quantity'),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _quantityController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(hintText: 'e.g. 100'),
                      validator: _numberValidator,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedUnit,
                      decoration: const InputDecoration(labelText: 'Unit'),
                      items: _units.map((unit) {
                        return DropdownMenuItem(value: unit, child: Text(unit));
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedUnit = value;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              _buildLabel('Price per Unit (ETB)'),
              TextFormField(
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  hintText: 'e.g. 8500',
                  prefixText: 'ETB ',
                ),
                validator: _numberValidator,
              ),
              const SizedBox(height: 18),

              _buildLabel('Location'),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  hintText: 'e.g. Bahir Dar, Amhara',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 18),

              _buildLabel('Availability'),
              DropdownButtonFormField<ProductAvailability>(
                initialValue: _availability,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.check_circle_outline),
                ),
                items: ProductAvailability.values.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status.label),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _availability = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 28),

              PrimaryButton(
                label: 'Publish Product',
                icon: Icons.publish_outlined,
                onPressed: _saveProduct,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
