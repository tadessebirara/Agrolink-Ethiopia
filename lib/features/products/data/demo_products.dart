import '../models/farmer_product.dart';
import '../models/product_category.dart';

class DemoProducts {
  DemoProducts._();

  static final List<FarmerProduct> products = [
    FarmerProduct(
      id: 'PROD-001',
      farmerId: 'FARM-001',
      farmerName: 'Abebe Kebede',
      name: 'White Teff',
      description: 'Quality white teff harvested from selected farmland.',
      category: ProductCategory.cereals,
      quantity: 120,
      unit: 'Quintal',
      pricePerUnit: 8500,
      location: 'Debre Markos, Amhara',
      availability: ProductAvailability.available,
      createdAt: DateTime(2026, 10, 20),
    ),
    FarmerProduct(
      id: 'PROD-002',
      farmerId: 'FARM-002',
      farmerName: 'Mekdes Alemu',
      name: 'Fresh Coffee Beans',
      description: 'Locally produced coffee beans ready for buyers.',
      category: ProductCategory.coffee,
      quantity: 35,
      unit: 'Quintal',
      pricePerUnit: 18000,
      location: 'Jimma, Oromia',
      availability: ProductAvailability.available,
      createdAt: DateTime(2026, 10, 22),
    ),
    FarmerProduct(
      id: 'PROD-003',
      farmerId: 'FARM-003',
      farmerName: 'Dawit Tadesse',
      name: 'Fresh Tomatoes',
      description: 'Freshly harvested tomatoes suitable for local markets.',
      category: ProductCategory.vegetables,
      quantity: 500,
      unit: 'Kg',
      pricePerUnit: 65,
      location: 'Bahir Dar, Amhara',
      availability: ProductAvailability.limited,
      createdAt: DateTime(2026, 10, 24),
    ),
    FarmerProduct(
      id: 'PROD-004',
      farmerId: 'FARM-004',
      farmerName: 'Hana Bekele',
      name: 'Red Kidney Beans',
      description: 'Clean and well-dried kidney beans for wholesale buyers.',
      category: ProductCategory.pulses,
      quantity: 80,
      unit: 'Quintal',
      pricePerUnit: 9200,
      location: 'Hawassa, Sidama',
      availability: ProductAvailability.available,
      createdAt: DateTime(2026, 10, 25),
    ),
    FarmerProduct(
      id: 'PROD-005',
      farmerId: 'FARM-005',
      farmerName: 'Solomon Girma',
      name: 'Natural Honey',
      description: 'Locally harvested natural honey.',
      category: ProductCategory.honey,
      quantity: 250,
      unit: 'Kg',
      pricePerUnit: 650,
      location: 'Injibara, Amhara',
      availability: ProductAvailability.available,
      createdAt: DateTime(2026, 10, 26),
    ),
    FarmerProduct(
      id: 'PROD-006',
      farmerId: 'FARM-006',
      farmerName: 'Tigist Worku',
      name: 'Fresh Avocado',
      description: 'Fresh avocados suitable for retailers and wholesalers.',
      category: ProductCategory.fruits,
      quantity: 300,
      unit: 'Kg',
      pricePerUnit: 90,
      location: 'Wolaita Sodo, South Ethiopia',
      availability: ProductAvailability.limited,
      createdAt: DateTime(2026, 10, 27),
    ),
    FarmerProduct(
      id: 'PROD-007',
      farmerId: 'FARM-007',
      farmerName: 'Kebede Mulu',
      name: 'Improved Maize',
      description: 'Dry maize grain suitable for food and feed purposes.',
      category: ProductCategory.cereals,
      quantity: 150,
      unit: 'Quintal',
      pricePerUnit: 5200,
      location: 'Gondar, Amhara',
      availability: ProductAvailability.available,
      createdAt: DateTime(2026, 10, 28),
    ),
    FarmerProduct(
      id: 'PROD-008',
      farmerId: 'FARM-008',
      farmerName: 'Marta Tesfaye',
      name: 'Fresh Milk',
      description: 'Fresh milk collected from a local dairy farm.',
      category: ProductCategory.dairy,
      quantity: 100,
      unit: 'Liter',
      pricePerUnit: 80,
      location: 'Adama, Oromia',
      availability: ProductAvailability.available,
      createdAt: DateTime(2026, 10, 29),
    ),
  ];

  static List<FarmerProduct> getAvailableProducts() {
    return products
        .where(
          (product) => product.availability != ProductAvailability.outOfStock,
        )
        .toList();
  }

  static List<FarmerProduct> getByCategory(ProductCategory category) {
    return products.where((product) => product.category == category).toList();
  }

  static List<FarmerProduct> search(String query) {
    final normalizedQuery = query.trim().toLowerCase();

    if (normalizedQuery.isEmpty) {
      return List.unmodifiable(products);
    }

    return products.where((product) {
      return product.name.toLowerCase().contains(normalizedQuery) ||
          product.category.label.toLowerCase().contains(normalizedQuery) ||
          product.location.toLowerCase().contains(normalizedQuery) ||
          product.farmerName.toLowerCase().contains(normalizedQuery);
    }).toList();
  }
}
