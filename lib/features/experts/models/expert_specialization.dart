enum ExpertSpecialization {
  cropProduction,
  plantPathology,
  soilScience,
  animalHealth,
  animalProduction,
  horticulture,
  fruitProduction,
  floriculture,
  irrigation,
  poultryProduction,
  beekeeping,
  agriculturalEngineering,
  other,
}

extension ExpertSpecializationExtension on ExpertSpecialization {
  String get label {
    switch (this) {
      case ExpertSpecialization.cropProduction:
        return 'Crop Production';

      case ExpertSpecialization.plantPathology:
        return 'Plant Pathology';

      case ExpertSpecialization.soilScience:
        return 'Soil Science';

      case ExpertSpecialization.animalHealth:
        return 'Animal Health';

      case ExpertSpecialization.animalProduction:
        return 'Animal Production';

      case ExpertSpecialization.horticulture:
        return 'Horticulture';

      case ExpertSpecialization.fruitProduction:
        return 'Fruit Production';

      case ExpertSpecialization.floriculture:
        return 'Floriculture';

      case ExpertSpecialization.irrigation:
        return 'Irrigation';

      case ExpertSpecialization.poultryProduction:
        return 'Poultry Production';

      case ExpertSpecialization.beekeeping:
        return 'Beekeeping';

      case ExpertSpecialization.agriculturalEngineering:
        return 'Agricultural Engineering';

      case ExpertSpecialization.other:
        return 'Other';
    }
  }
}
