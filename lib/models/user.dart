import 'user_role.dart';

class User {
  final String id;
  final String fullName;
  final String phoneNumber;
  final String email;
  final String location;
  final UserRole role;
  final String? profileImageUrl;
  final bool isVerified;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final Map<String, dynamic> roleSpecificData;

  User({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.email,
    required this.location,
    required this.role,
    this.profileImageUrl,
    this.isVerified = false,
    this.isActive = true,
    required this.createdAt,
    this.lastLoginAt,
    this.roleSpecificData = const {},
  });

  User copyWith({
    String? id,
    String? fullName,
    String? phoneNumber,
    String? email,
    String? location,
    UserRole? role,
    String? profileImageUrl,
    bool? isVerified,
    bool? isActive,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    Map<String, dynamic>? roleSpecificData,
  }) {
    return User(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      location: location ?? this.location,
      role: role ?? this.role,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      isVerified: isVerified ?? this.isVerified,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      roleSpecificData: roleSpecificData ?? this.roleSpecificData,
    );
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      phoneNumber: json['phoneNumber'] as String,
      email: json['email'] as String,
      location: json['location'] as String,
      role: UserRole.fromString(json['role'] as String),
      profileImageUrl: json['profileImageUrl'] as String?,
      isVerified: json['isVerified'] as bool? ?? false,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastLoginAt: json['lastLoginAt'] != null
          ? DateTime.parse(json['lastLoginAt'] as String)
          : null,
      roleSpecificData: json['roleSpecificData'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'email': email,
      'location': location,
      'role': role.name,
      'profileImageUrl': profileImageUrl,
      'isVerified': isVerified,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
      'roleSpecificData': roleSpecificData,
    };
  }

  String get displayName {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first} ${parts.last[0]}.';
    }
    return fullName;
  }

  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return fullName.substring(0, 1).toUpperCase();
  }

  bool get isFarmer => role == UserRole.farmer;
  bool get isAgent => role == UserRole.agent;
  bool get isSupplier => role == UserRole.supplier;
  bool get isTrader => role == UserRole.trader;
  bool get isExpert => role == UserRole.expert;
  bool get isBuyer => role == UserRole.buyer;

  bool hasPermission(String permission) {
    return role.permissions.contains(permission);
  }
}

class FarmerProfile {
  final String userId;
  final String farmName;
  final double farmSizeHectares;
  final List<String> crops;
  final List<String> livestock;
  final String farmingExperience;
  final List<String> certifications;
  final String? farmDescription;
  final List<String> images;

  const FarmerProfile({
    required this.userId,
    required this.farmName,
    required this.farmSizeHectares,
    required this.crops,
    required this.livestock,
    required this.farmingExperience,
    required this.certifications,
    this.farmDescription,
    this.images = const [],
  });

  FarmerProfile copyWith({
    String? userId,
    String? farmName,
    double? farmSizeHectares,
    List<String>? crops,
    List<String>? livestock,
    String? farmingExperience,
    List<String>? certifications,
    String? farmDescription,
    List<String>? images,
  }) {
    return FarmerProfile(
      userId: userId ?? this.userId,
      farmName: farmName ?? this.farmName,
      farmSizeHectares: farmSizeHectares ?? this.farmSizeHectares,
      crops: crops ?? this.crops,
      livestock: livestock ?? this.livestock,
      farmingExperience: farmingExperience ?? this.farmingExperience,
      certifications: certifications ?? this.certifications,
      farmDescription: farmDescription ?? this.farmDescription,
      images: images ?? this.images,
    );
  }
}

class AgentProfile {
  final String userId;
  final String organization;
  final String employeeId;
  final List<String> assignedRegions;
  final List<String> specializations;
  final int farmersSupported;
  final String? bio;
  final DateTime hireDate;

  const AgentProfile({
    required this.userId,
    required this.organization,
    required this.employeeId,
    required this.assignedRegions,
    required this.specializations,
    required this.farmersSupported,
    this.bio,
    required this.hireDate,
  });
}

class SupplierProfile {
  final String userId;
  final String businessName;
  final String businessLicense;
  final List<String> productCategories;
  final String businessAddress;
  final String? description;
  final List<String> images;
  final bool deliveryAvailable;
  final List<String> deliveryRegions;

  const SupplierProfile({
    required this.userId,
    required this.businessName,
    required this.businessLicense,
    required this.productCategories,
    required this.businessAddress,
    this.description,
    this.images = const [],
    this.deliveryAvailable = true,
    this.deliveryRegions = const [],
  });
}

class TraderProfile {
  final String userId;
  final String businessName;
  final String tradeLicense;
  final List<String> tradingCategories;
  final List<String> operatingRegions;
  final String? description;
  final double rating;
  final int completedTrades;

  const TraderProfile({
    required this.userId,
    required this.businessName,
    required this.tradeLicense,
    required this.tradingCategories,
    required this.operatingRegions,
    this.description,
    this.rating = 0.0,
    this.completedTrades = 0,
  });
}

class ExpertProfile {
  final String userId;
  final String professionalTitle;
  final String organization;
  final List<String> specializations;
  final int yearsOfExperience;
  final String education;
  final String? bio;
  final double rating;
  final int consultationsCompleted;
  final List<String> languages;
  final bool availableForChat;
  final bool availableForVideoCall;

  const ExpertProfile({
    required this.userId,
    required this.professionalTitle,
    required this.organization,
    required this.specializations,
    required this.yearsOfExperience,
    required this.education,
    this.bio,
    this.rating = 0.0,
    this.consultationsCompleted = 0,
    this.languages = const ['English', 'Amharic'],
    this.availableForChat = true,
    this.availableForVideoCall = false,
  });
}

class BuyerProfile {
  final String userId;
  final String businessName;
  final String? businessType;
  final List<String> interestedCategories;
  final List<String> preferredRegions;
  final String? description;
  final double rating;
  final int completedPurchases;

  const BuyerProfile({
    required this.userId,
    required this.businessName,
    this.businessType,
    required this.interestedCategories,
    required this.preferredRegions,
    this.description,
    this.rating = 0.0,
    this.completedPurchases = 0,
  });
}
