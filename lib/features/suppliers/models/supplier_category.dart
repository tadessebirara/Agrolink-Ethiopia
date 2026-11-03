enum SupplierCategory {
  seedsAndSeedlings,
  fertilizers,
  agrochemicals,
  agriculturalMachinery,
  irrigationMaterials,
  animalFeed,
  veterinaryInputs,
  other,
}

extension SupplierCategoryExtension on SupplierCategory {
  String get label {
    switch (this) {
      case SupplierCategory.seedsAndSeedlings:
        return 'Seeds & Seedlings';
      case SupplierCategory.fertilizers:
        return 'Fertilizers';
      case SupplierCategory.agrochemicals:
        return 'Agrochemicals';
      case SupplierCategory.agriculturalMachinery:
        return 'Agricultural Machinery';
      case SupplierCategory.irrigationMaterials:
        return 'Irrigation Materials';
      case SupplierCategory.animalFeed:
        return 'Animal Feed';
      case SupplierCategory.veterinaryInputs:
        return 'Veterinary Inputs';
      case SupplierCategory.other:
        return 'Other Agricultural Inputs';
    }
  }
}
