import '../models/supplier.dart';
import '../models/supplier_category.dart';

class DemoSuppliers {
  DemoSuppliers._();

  // Illustrative sample records for the MVP.
  // These are not verified real-world supplier organizations.

  static final List<Supplier> suppliers = [
    Supplier(
      id: 'SUP-001',
      name: 'Green Harvest Agricultural Inputs',
      description:
          'Agricultural input supplier offering seeds, fertilizers, '
          'and crop production materials.',
      categories: const [
        SupplierCategory.seedsAndSeedlings,
        SupplierCategory.fertilizers,
      ],
      location: 'Bahir Dar, Amhara',
      phoneNumber: 'Demo contact not available',
      address: 'Bahir Dar, Amhara, Ethiopia',
      productsOffered: const [
        'Improved Maize Seeds',
        'Wheat Seeds',
        'Organic Fertilizer',
        'NPK Fertilizer',
      ],
      isVerified: false,
      createdAt: DateTime(2026, 10, 10),
    ),
    Supplier(
      id: 'SUP-002',
      name: 'AgroCare Input Center',
      description:
          'Supplier of agricultural crop protection and plant health '
          'products.',
      categories: const [
        SupplierCategory.agrochemicals,
        SupplierCategory.seedsAndSeedlings,
      ],
      location: 'Injibara, Amhara',
      phoneNumber: 'Demo contact not available',
      address: 'Injibara, Amhara, Ethiopia',
      productsOffered: const [
        'Crop Protection Products',
        'Vegetable Seeds',
        'Seed Treatment Products',
      ],
      isVerified: false,
      createdAt: DateTime(2026, 10, 12),
    ),
    Supplier(
      id: 'SUP-003',
      name: 'FarmTech Equipment Solutions',
      description:
          'Agricultural equipment and machinery provider for '
          'small and medium-scale farming activities.',
      categories: const [
        SupplierCategory.agriculturalMachinery,
        SupplierCategory.irrigationMaterials,
      ],
      location: 'Addis Ababa',
      phoneNumber: 'Demo contact not available',
      address: 'Addis Ababa, Ethiopia',
      productsOffered: const [
        'Water Pumps',
        'Sprayers',
        'Small Farm Equipment',
        'Irrigation Pipes',
      ],
      isVerified: false,
      createdAt: DateTime(2026, 10, 14),
    ),
    Supplier(
      id: 'SUP-004',
      name: 'Modern Irrigation Supplies',
      description:
          'Provider of irrigation equipment and water management '
          'materials for agricultural production.',
      categories: const [SupplierCategory.irrigationMaterials],
      location: 'Adama, Oromia',
      phoneNumber: 'Demo contact not available',
      address: 'Adama, Oromia, Ethiopia',
      productsOffered: const [
        'Drip Irrigation Kits',
        'Water Pipes',
        'Water Pumps',
        'Sprinkler Systems',
      ],
      isVerified: false,
      createdAt: DateTime(2026, 10, 16),
    ),
    Supplier(
      id: 'SUP-005',
      name: 'Livestock Care Supplies',
      description:
          'Agricultural input supplier focused on livestock feed '
          'and animal health products.',
      categories: const [
        SupplierCategory.animalFeed,
        SupplierCategory.veterinaryInputs,
      ],
      location: 'Hawassa, Sidama',
      phoneNumber: 'Demo contact not available',
      address: 'Hawassa, Sidama, Ethiopia',
      productsOffered: const [
        'Animal Feed',
        'Poultry Feed',
        'Livestock Nutrition Products',
        'Veterinary Supplies',
      ],
      isVerified: false,
      createdAt: DateTime(2026, 10, 18),
    ),
    Supplier(
      id: 'SUP-006',
      name: 'Quality Seed Distribution Center',
      description:
          'Supplier of selected agricultural seeds and seedlings '
          'for different farming activities.',
      categories: const [SupplierCategory.seedsAndSeedlings],
      location: 'Jimma, Oromia',
      phoneNumber: 'Demo contact not available',
      address: 'Jimma, Oromia, Ethiopia',
      productsOffered: const [
        'Coffee Seedlings',
        'Maize Seeds',
        'Vegetable Seeds',
        'Fruit Seedlings',
      ],
      isVerified: false,
      createdAt: DateTime(2026, 10, 20),
    ),
    Supplier(
      id: 'SUP-007',
      name: 'AgriGrow Fertilizer Center',
      description:
          'Agricultural input supplier focused on soil fertility '
          'and crop nutrition products.',
      categories: const [
        SupplierCategory.fertilizers,
        SupplierCategory.agrochemicals,
      ],
      location: 'Gondar, Amhara',
      phoneNumber: 'Demo contact not available',
      address: 'Gondar, Amhara, Ethiopia',
      productsOffered: const [
        'NPK Fertilizer',
        'Urea Fertilizer',
        'Soil Improvement Products',
      ],
      isVerified: false,
      createdAt: DateTime(2026, 10, 22),
    ),
  ];

  static List<Supplier> getByCategory(SupplierCategory category) {
    return suppliers
        .where((supplier) => supplier.belongsToCategory(category))
        .toList();
  }

  static List<Supplier> search(String query) {
    final normalizedQuery = query.trim().toLowerCase();

    if (normalizedQuery.isEmpty) {
      return List.unmodifiable(suppliers);
    }

    return suppliers.where((supplier) {
      final matchesName = supplier.name.toLowerCase().contains(normalizedQuery);

      final matchesLocation = supplier.location.toLowerCase().contains(
        normalizedQuery,
      );

      final matchesDescription = supplier.description.toLowerCase().contains(
        normalizedQuery,
      );

      final matchesCategory = supplier.categories.any(
        (category) => category.label.toLowerCase().contains(normalizedQuery),
      );

      final matchesProducts = supplier.productsOffered.any(
        (product) => product.toLowerCase().contains(normalizedQuery),
      );

      return matchesName ||
          matchesLocation ||
          matchesDescription ||
          matchesCategory ||
          matchesProducts;
    }).toList();
  }

  static List<Supplier> getVerifiedSuppliers() {
    return suppliers.where((supplier) => supplier.isVerified).toList();
  }
}
