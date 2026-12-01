enum AgriculturalInterest {
  cropProduction,
  livestock,
  poultry,
  fruitProduction,
  vegetableProduction,
  floriculture,
  beekeeping,
  fishery,
  agroforestry,
  other,
}

extension AgriculturalInterestExtension on AgriculturalInterest {
  String get label {
    switch (this) {
      case AgriculturalInterest.cropProduction:
        return 'Crop Production';
      case AgriculturalInterest.livestock:
        return 'Livestock';
      case AgriculturalInterest.poultry:
        return 'Poultry';
      case AgriculturalInterest.fruitProduction:
        return 'Fruit Production';
      case AgriculturalInterest.vegetableProduction:
        return 'Vegetable Production';
      case AgriculturalInterest.floriculture:
        return 'Floriculture';
      case AgriculturalInterest.beekeeping:
        return 'Beekeeping';
      case AgriculturalInterest.fishery:
        return 'Fishery';
      case AgriculturalInterest.agroforestry:
        return 'Agroforestry';
      case AgriculturalInterest.other:
        return 'Other';
    }
  }
}

class FarmerProfile {
  final String id;
  final String fullName;
  final String phoneNumber;
  final String location;
  final List<AgriculturalInterest> interests;

  const FarmerProfile({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.location,
    this.interests = const [],
  });

  FarmerProfile copyWith({
    String? id,
    String? fullName,
    String? phoneNumber,
    String? location,
    List<AgriculturalInterest>? interests,
  }) {
    return FarmerProfile(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      location: location ?? this.location,
      interests: interests ?? this.interests,
    );
  }
}
