import '../models/farmer_product.dart';

abstract interface class ProductRepository {
  Future<List<FarmerProduct>> getProducts();

  Future<FarmerProduct> createProduct(FarmerProduct product);

  Future<FarmerProduct> updateProduct(FarmerProduct product);

  Future<void> deleteProduct(String productId, {required String ownerId});
}
