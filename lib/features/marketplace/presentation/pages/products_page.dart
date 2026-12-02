import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/features/authentication/data/auth_provider.dart';
import 'package:mobile_app/features/marketplace/presentation/providers/product_provider.dart';
import '../../models/farmer_product.dart';
import '../../models/product_category.dart';
import '../widgets/product_card.dart';
import '../widgets/product_category_filter.dart';
import 'add_product_page.dart';
import 'package:mobile_app/core/widgets/app_empty_state.dart';
import 'product_details_page.dart';

class ProductsPage extends ConsumerStatefulWidget {
  const ProductsPage({super.key});

  @override
  ConsumerState<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends ConsumerState<ProductsPage> {
  final TextEditingController _searchController = TextEditingController();

  ProductCategory? _selectedCategory;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<FarmerProduct> _filteredProducts(List<FarmerProduct> products) {
    return products.where((product) {
      final matchesCategory =
          _selectedCategory == null || product.category == _selectedCategory;

      final query = _searchQuery.trim().toLowerCase();

      final matchesSearch =
          query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.location.toLowerCase().contains(query) ||
          product.farmerName.toLowerCase().contains(query) ||
          product.category.label.toLowerCase().contains(query);

      return matchesCategory && matchesSearch;
    }).toList();
  }

  Future<void> _openAddProductPage() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) {
          return AddProductPage(
            sellerId: user.id,
            sellerName: user.fullName,
            sellerLocation: user.location,
            onSave: (product) async {
              try {
                await ref.read(productProvider.notifier).createProduct(product);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Demo listing published successfully.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              } catch (error) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Could not publish listing: $error')),
                );
              }
            },
          );
        },
      ),
    );
  }

  void _openProductDetails(FarmerProduct product) {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailsPage(product: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productState = ref.watch(productProvider);
    final user = ref.watch(currentUserProvider);
    final filteredProducts = _filteredProducts(productState.products);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Agricultural Products',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Discover products from local farmers.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (user?.role.canManageProducts ?? false)
                        IconButton.filled(
                          onPressed: _openAddProductPage,
                          tooltip: 'Add product',
                          icon: const Icon(Icons.add),
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search products or locations...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                });
                              },
                              icon: const Icon(Icons.clear),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 18),

                  Text(
                    'Browse by category',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),

                  ProductCategoryFilter(
                    selectedCategory: _selectedCategory,
                    onSelected: (category) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                  ),
                ],
              ),
            ),

            Expanded(
              child: productState.isLoading && productState.products.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : productState.error != null && productState.products.isEmpty
                  ? Center(
                      child: Text(
                        'Could not load listings: ${productState.error}',
                      ),
                    )
                  : filteredProducts.isEmpty
                  ? _buildEmptyState()
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                      itemCount: filteredProducts.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final product = filteredProducts[index];

                        return ProductCard(
                          product: product,
                          onTap: () => _openProductDetails(product),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const FarmerEmptyState(
      title: 'No products found',
      message: 'Try another search term or select a different category.',
    );
  }
}
