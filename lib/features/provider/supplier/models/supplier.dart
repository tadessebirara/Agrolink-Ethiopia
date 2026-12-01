import 'supplier_category.dart';

class Supplier {
  final String id;
  final String name;
  final String description;
  final List<SupplierCategory> categories;
  final String location;
  final String phoneNumber;
  final String address;
  final List<String> productsOffered;
  final bool isVerified;
  final DateTime? createdAt;

  const Supplier({
    required this.id,
    required this.name,
    required this.description,
    required this.categories,
    required this.location,
    required this.phoneNumber,
    required this.address,
    required this.productsOffered,
    this.isVerified = false,
    this.createdAt,
  });

  Supplier copyWith({
    String? id,
    String? name,
    String? description,
    List<SupplierCategory>? categories,
    String? location,
    String? phoneNumber,
    String? address,
    List<String>? productsOffered,
    bool? isVerified,
    DateTime? createdAt,
  }) {
    return Supplier(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      categories: categories ?? this.categories,
      location: location ?? this.location,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      productsOffered: productsOffered ?? this.productsOffered,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool belongsToCategory(SupplierCategory category) {
    return categories.contains(category);
  }
}
