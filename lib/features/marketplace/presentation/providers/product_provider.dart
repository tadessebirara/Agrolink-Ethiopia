import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/demo_product_repository.dart';
import '../../domain/product_repository.dart';
import '../../models/farmer_product.dart';

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => DemoProductRepository(),
);

class ProductCatalogState {
  final List<FarmerProduct> products;
  final bool isLoading;
  final String? error;

  const ProductCatalogState({
    this.products = const [],
    this.isLoading = false,
    this.error,
  });

  ProductCatalogState copyWith({
    List<FarmerProduct>? products,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) => ProductCatalogState(
    products: products ?? this.products,
    isLoading: isLoading ?? this.isLoading,
    error: clearError ? null : error ?? this.error,
  );
}

class ProductNotifier extends StateNotifier<ProductCatalogState> {
  final ProductRepository _repository;

  ProductNotifier(this._repository)
    : super(const ProductCatalogState(isLoading: true)) {
    _load();
  }

  Future<void> _load() async {
    try {
      state = state.copyWith(
        products: await _repository.getProducts(),
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(isLoading: false, error: error.toString());
    }
  }

  Future<void> createProduct(FarmerProduct product) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final saved = await _repository.createProduct(product);
      state = state.copyWith(
        products: [saved, ...state.products],
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(isLoading: false, error: error.toString());
      rethrow;
    }
  }

  Future<void> deleteProduct(
    String productId, {
    required String ownerId,
  }) async {
    await _repository.deleteProduct(productId, ownerId: ownerId);
    state = state.copyWith(
      products: state.products.where((item) => item.id != productId).toList(),
    );
  }
}

final productProvider =
    StateNotifierProvider<ProductNotifier, ProductCatalogState>(
      (ref) => ProductNotifier(ref.watch(productRepositoryProvider)),
    );
