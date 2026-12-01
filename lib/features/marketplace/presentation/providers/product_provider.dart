import 'package:flutter/material.dart';

class ProductFilterDemo extends StatefulWidget {
  const ProductFilterDemo({super.key});

  @override
  State<ProductFilterDemo> createState() => _ProductFilterDemoState();
}

class _ProductFilterDemoState extends State<ProductFilterDemo> {
  String _selectedCategory = 'All';

  final List<String> _categories = ['All', 'Seeds', 'Fertilizer', 'Equipment'];

  final List<Map<String, String>> _products = [
    {'name': 'Maize Seeds', 'category': 'Seeds'},
    {'name': 'Wheat Seeds', 'category': 'Seeds'},
    {'name': 'Organic Fertilizer', 'category': 'Fertilizer'},
    {'name': 'Water Pump', 'category': 'Equipment'},
  ];

  @override
  Widget build(BuildContext context) {
    final filteredProducts = _selectedCategory == 'All'
        ? _products
        : _products
              .where((product) => product['category'] == _selectedCategory)
              .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Product Filter')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              children: _categories.map((category) {
                return ChoiceChip(
                  label: Text(category),
                  selected: _selectedCategory == category,
                  onSelected: (_) {
                    setState(() {
                      _selectedCategory = category;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text('Products: ${filteredProducts.length}'),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: filteredProducts.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    leading: const Icon(Icons.inventory_2),
                    title: Text(filteredProducts[index]['name']!),
                    subtitle: Text(filteredProducts[index]['category']!),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
