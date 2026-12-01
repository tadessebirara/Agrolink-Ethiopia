import 'product_category.dart';

enum ProductAvailability { available, limited, outOfStock }

extension ProductAvailabilityExtension on ProductAvailability {
  String get label {
    switch (this) {
      case ProductAvailability.available:
        return 'Available';
      case ProductAvailability.limited:
        return 'Limited Stock';
      case ProductAvailability.outOfStock:
        return 'Out of Stock';
    }
  }
}

class FarmerProduct {
  final String id;
  final String farmerId;
  final String farmerName;
  final String name;
  final String description;
  final ProductCategory category;
  final double quantity;
  final String unit;
  final double pricePerUnit;
  final String location;
  final String? imageUrl;
  final ProductAvailability availability;
  final DateTime createdAt;

  const FarmerProduct({
    required this.id,
    required this.farmerId,
    required this.farmerName,
    required this.name,
    required this.description,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.pricePerUnit,
    required this.location,
    this.imageUrl,
    this.availability = ProductAvailability.available,
    required this.createdAt,
  });

  double get totalValue => quantity * pricePerUnit;

  FarmerProduct copyWith({
    String? id,
    String? farmerId,
    String? farmerName,
    String? name,
    String? description,
    ProductCategory? category,
    double? quantity,
    String? unit,
    double? pricePerUnit,
    String? location,
    String? imageUrl,
    ProductAvailability? availability,
    DateTime? createdAt,
  }) {
    return FarmerProduct(
      id: id ?? this.id,
      farmerId: farmerId ?? this.farmerId,
      farmerName: farmerName ?? this.farmerName,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      pricePerUnit: pricePerUnit ?? this.pricePerUnit,
      location: location ?? this.location,
      imageUrl: imageUrl ?? this.imageUrl,
      availability: availability ?? this.availability,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
