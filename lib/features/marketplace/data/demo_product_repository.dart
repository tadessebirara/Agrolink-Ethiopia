import '../domain/product_repository.dart';
import '../models/farmer_product.dart';
import 'demo_products.dart';

class DemoProductRepository implements ProductRepository {
  final List<FarmerProduct> _products = List<FarmerProduct>.of(
    DemoProducts.getAvailableProducts(),
  );

  @override
  Future<List<FarmerProduct>> getProducts() async =>
      List<FarmerProduct>.unmodifiable(_products);

  @override
  Future<FarmerProduct> createProduct(FarmerProduct product) async {
    _products.insert(0, product);
    return product;
  }

  @override
  Future<FarmerProduct> updateProduct(FarmerProduct product) async {
    final index = _products.indexWhere((item) => item.id == product.id);
    if (index < 0) throw StateError('Product not found.');
    if (_products[index].farmerId != product.farmerId) {
      throw StateError('You can only edit your own listing.');
    }
    _products[index] = product;
    return product;
  }

  @override
  Future<void> deleteProduct(
    String productId, {
    required String ownerId,
  }) async {
    final index = _products.indexWhere((item) => item.id == productId);
    if (index < 0) throw StateError('Product not found.');
    if (_products[index].farmerId != ownerId) {
      throw StateError('You can only remove your own listing.');
    }
    _products.removeAt(index);
  }
}
