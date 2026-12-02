import 'package:mobile_app/models/user.dart';
import 'package:mobile_app/models/user_role.dart';

class DemoUsers {
  DemoUsers._();

  static List<User> get users => [
    // Farmers
    User(
      id: 'FAR001',
      fullName: 'Abebe Kebede',
      phoneNumber: '+251911234567',
      email: 'abebe.kebede@demo.agrolink.et',
      location: 'Bahir Dar, Amhara',
      role: UserRole.farmer,
      isVerified: true,
      createdAt: DateTime(2024, 1, 15),
      lastLoginAt: DateTime.now().subtract(const Duration(hours: 2)),
      roleSpecificData: {
        'farmName': 'Abebe Family Farm',
        'farmSizeHectares': 5.5,
        'crops': ['Teff', 'Wheat', 'Maize', 'Chickpea'],
        'livestock': ['Cattle (5)', 'Sheep (12)'],
        'farmingExperience': '15 years',
        'certifications': ['Organic Certified', 'Good Agricultural Practices'],
      },
    ),
    User(
      id: 'FAR002',
      fullName: 'Mekdes Alemu',
      phoneNumber: '+251922345678',
      email: 'mekdes.alemu@demo.agrolink.et',
      location: 'Hawassa, Sidama',
      role: UserRole.farmer,
      isVerified: true,
      createdAt: DateTime(2024, 2, 20),
      lastLoginAt: DateTime.now().subtract(const Duration(hours: 5)),
      roleSpecificData: {
        'farmName': 'Mekdes Organic Farm',
        'farmSizeHectares': 3.2,
        'crops': ['Coffee', 'Enset', 'Avocado', 'Mango'],
        'livestock': ['Goats (8)', 'Chickens (25)'],
        'farmingExperience': '8 years',
        'certifications': ['Organic Certified', 'Rainforest Alliance'],
      },
    ),
    User(
      id: 'FAR003',
      fullName: 'Dawit Tesfaye',
      phoneNumber: '+251933456789',
      email: 'dawit.tesfaye@demo.agrolink.et',
      location: 'Adama, Oromia',
      role: UserRole.farmer,
      isVerified: false,
      createdAt: DateTime(2024, 3, 10),
      lastLoginAt: DateTime.now().subtract(const Duration(days: 1)),
      roleSpecificData: {
        'farmName': 'Tesfaye Vegetable Farm',
        'farmSizeHectares': 2.8,
        'crops': ['Tomato', 'Onion', 'Pepper', 'Cabbage', 'Carrot'],
        'livestock': [],
        'farmingExperience': '5 years',
        'certifications': ['GAP Certified'],
      },
    ),

    // Agents
    User(
      id: 'AGT001',
      fullName: 'Samuel Bekele',
      phoneNumber: '+251944567890',
      email: 'samuel.bekele@moa.gov.et',
      location: 'Bahir Dar, Amhara',
      role: UserRole.agent,
      isVerified: true,
      createdAt: DateTime(2023, 6, 1),
      lastLoginAt: DateTime.now().subtract(const Duration(minutes: 30)),
      roleSpecificData: {
        'organization': 'Ministry of Agriculture - Amhara Region',
        'employeeId': 'MOA-AMH-001',
        'assignedRegions': ['Bahir Dar Zuria', 'Gondar Zuria', 'Debre Tabor'],
        'specializations': [
          'Crop Production',
          'Irrigation',
          'Soil Conservation',
        ],
        'farmersSupported': 47,
        'hireDate': '2020-01-15',
      },
    ),
    User(
      id: 'AGT002',
      fullName: 'Hana Getachew',
      phoneNumber: '+251955678901',
      email: 'hana.getachew@moa.gov.et',
      location: 'Hawassa, Sidama',
      role: UserRole.agent,
      isVerified: true,
      createdAt: DateTime(2023, 8, 15),
      lastLoginAt: DateTime.now().subtract(const Duration(hours: 1)),
      roleSpecificData: {
        'organization': 'Ministry of Agriculture - Sidama Region',
        'employeeId': 'MOA-SID-002',
        'assignedRegions': ['Hawassa Zuria', 'Yirgalem', 'Dale'],
        'specializations': [
          'Coffee Production',
          'Agroforestry',
          'Climate Smart Agriculture',
        ],
        'farmersSupported': 32,
        'hireDate': '2021-03-20',
      },
    ),

    // Suppliers
    User(
      id: 'SUP001',
      fullName: 'Tadesse Mengistu',
      phoneNumber: '+251966789012',
      email: 'tadesse@ethioagriinputs.com',
      location: 'Addis Ababa',
      role: UserRole.supplier,
      isVerified: true,
      createdAt: DateTime(2023, 4, 10),
      lastLoginAt: DateTime.now().subtract(const Duration(hours: 3)),
      roleSpecificData: {
        'businessName': 'Ethio Agri Inputs PLC',
        'businessLicense': 'BL-2023-004521',
        'productCategories': [
          'Seeds',
          'Fertilizers',
          'Pesticides',
          'Farm Equipment',
        ],
        'businessAddress': 'Bole Subcity, Addis Ababa',
        'description':
            'Leading supplier of quality agricultural inputs in Ethiopia',
        'deliveryAvailable': true,
        'deliveryRegions': ['Addis Ababa', 'Oromia', 'Amhara', 'Sidama'],
      },
    ),
    User(
      id: 'SUP002',
      fullName: 'Rahel Worku',
      phoneNumber: '+251977890123',
      email: 'rahel@greenfieldseeds.et',
      location: 'Adama, Oromia',
      role: UserRole.supplier,
      isVerified: true,
      createdAt: DateTime(2023, 9, 5),
      lastLoginAt: DateTime.now().subtract(const Duration(hours: 4)),
      roleSpecificData: {
        'businessName': 'Greenfield Seeds & Fertilizers',
        'businessLicense': 'BL-2023-007834',
        'productCategories': ['Seeds', 'Organic Fertilizers', 'Bio-pesticides'],
        'businessAddress': 'Adama Industrial Zone, Oromia',
        'description': 'Specialized in certified seeds and organic farm inputs',
        'deliveryAvailable': true,
        'deliveryRegions': ['Oromia', 'Addis Ababa', 'Dire Dawa'],
      },
    ),

    // Traders
    User(
      id: 'TRD001',
      fullName: 'Yonas Haile',
      phoneNumber: '+251988901234',
      email: 'yonas@ethiopiagraintrade.com',
      location: 'Addis Ababa',
      role: UserRole.trader,
      isVerified: true,
      createdAt: DateTime(2023, 5, 20),
      lastLoginAt: DateTime.now().subtract(const Duration(minutes: 45)),
      roleSpecificData: {
        'businessName': 'Ethiopia Grain Trade PLC',
        'tradeLicense': 'TL-2023-001234',
        'tradingCategories': ['Cereals', 'Pulses', 'Oilseeds', 'Spices'],
        'operatingRegions': ['National', 'Export Markets'],
        'description':
            'Major grain trader connecting Ethiopian farmers to global markets',
        'rating': 4.8,
        'completedTrades': 156,
      },
    ),
    User(
      id: 'TRD002',
      fullName: 'Fatima Ahmed',
      phoneNumber: '+251999012345',
      email: 'fatima@hararcoffeexporters.et',
      location: 'Dire Dawa',
      role: UserRole.trader,
      isVerified: true,
      createdAt: DateTime(2023, 11, 1),
      lastLoginAt: DateTime.now().subtract(const Duration(hours: 2)),
      roleSpecificData: {
        'businessName': 'Harar Coffee Exporters',
        'tradeLicense': 'TL-2023-005678',
        'tradingCategories': ['Coffee', 'Sesame', 'Chat'],
        'operatingRegions': ['Hararghe', 'Dire Dawa', 'Export'],
        'description':
            'Specialty coffee exporter working directly with smallholder farmers',
        'rating': 4.9,
        'completedTrades': 89,
      },
    ),

    // Experts
    User(
      id: 'EXP001',
      fullName: 'Dr. Abebe Mekonnen',
      phoneNumber: '+251911111222',
      email: 'abebe.mekonnen@eiar.gov.et',
      location: 'Bahir Dar, Amhara',
      role: UserRole.expert,
      isVerified: true,
      createdAt: DateTime(2023, 3, 1),
      lastLoginAt: DateTime.now().subtract(const Duration(hours: 1)),
      roleSpecificData: {
        'professionalTitle': 'Senior Crop Production Specialist',
        'organization': 'Ethiopian Institute of Agricultural Research (EIAR)',
        'specializations': ['Crop Production', 'Soil Science', 'Agronomy'],
        'yearsOfExperience': 18,
        'education': 'PhD in Agronomy, Addis Ababa University',
        'bio': 'Leading researcher in teff and wheat improvement programs.',
        'rating': 4.9,
        'consultationsCompleted': 234,
        'availableForChat': true,
        'availableForVideoCall': true,
      },
    ),
    User(
      id: 'EXP002',
      fullName: 'Dr. Mekdes Tadesse',
      phoneNumber: '+251922222333',
      email: 'mekdes.tadesse@eiar.gov.et',
      location: 'Addis Ababa',
      role: UserRole.expert,
      isVerified: true,
      createdAt: DateTime(2023, 7, 15),
      lastLoginAt: DateTime.now().subtract(const Duration(hours: 3)),
      roleSpecificData: {
        'professionalTitle': 'Plant Pathologist',
        'organization': 'Ethiopian Institute of Agricultural Research (EIAR)',
        'specializations': [
          'Plant Pathology',
          'Integrated Pest Management',
          'Crop Protection',
        ],
        'yearsOfExperience': 12,
        'education': 'PhD in Plant Pathology, Haramaya University',
        'bio': 'Expert in wheat rust and teff disease management.',
        'rating': 4.8,
        'consultationsCompleted': 187,
        'availableForChat': true,
        'availableForVideoCall': false,
      },
    ),
    User(
      id: 'EXP003',
      fullName: 'Dr. Dawit Alemu',
      phoneNumber: '+251933333444',
      email: 'dawit.alemu@nvri.gov.et',
      location: 'Hawassa, Sidama',
      role: UserRole.expert,
      isVerified: true,
      createdAt: DateTime(2023, 10, 1),
      lastLoginAt: DateTime.now().subtract(const Duration(minutes: 15)),
      roleSpecificData: {
        'professionalTitle': 'Veterinary Specialist',
        'organization': 'National Veterinary Research Institute (NVRI)',
        'specializations': [
          'Animal Health',
          'Livestock Production',
          'Dairy Technology',
        ],
        'yearsOfExperience': 15,
        'education':
            'DVM, MSc in Veterinary Epidemiology, Addis Ababa University',
        'bio':
            'Specialist in dairy cattle health and productivity enhancement.',
        'rating': 4.7,
        'consultationsCompleted': 145,
        'availableForChat': true,
        'availableForVideoCall': true,
      },
    ),

    // Buyers
    User(
      id: 'BYR001',
      fullName: 'Meron Getachew',
      phoneNumber: '+251944444555',
      email: 'meron@addisfoodprocessing.com',
      location: 'Addis Ababa',
      role: UserRole.buyer,
      isVerified: true,
      createdAt: DateTime(2024, 1, 10),
      lastLoginAt: DateTime.now().subtract(const Duration(hours: 2)),
      roleSpecificData: {
        'businessName': 'Addis Food Processing PLC',
        'businessType': 'Food Processor',
        'interestedCategories': [
          'Wheat',
          'Teff',
          'Maize',
          'Sesame',
          'Chickpea',
        ],
        'preferredRegions': ['Oromia', 'Amhara', 'Tigray'],
        'description':
            'Large scale food processor sourcing directly from farmers',
        'rating': 4.6,
        'completedPurchases': 78,
      },
    ),
    User(
      id: 'BYR002',
      fullName: 'Ahmed Hassan',
      phoneNumber: '+251955555666',
      email: 'ahmed@ethioexporttrading.com',
      location: 'Dire Dawa',
      role: UserRole.buyer,
      isVerified: true,
      createdAt: DateTime(2024, 2, 15),
      lastLoginAt: DateTime.now().subtract(const Duration(days: 1)),
      roleSpecificData: {
        'businessName': 'Ethio Export Trading',
        'businessType': 'Exporter',
        'interestedCategories': ['Coffee', 'Sesame', 'Spices', 'Pulses'],
        'preferredRegions': ['Hararghe', 'Sidama', 'Yirgacheffe', 'Jimma'],
        'description':
            'Export company specializing in premium Ethiopian agricultural products',
        'rating': 4.7,
        'completedPurchases': 45,
      },
    ),
  ];

  static List<User> getByRole(UserRole role) {
    return users.where((u) => u.role == role).toList();
  }

  static User? getById(String id) {
    try {
      return users.firstWhere((u) => u.id == id);
    } catch (_) {
      return null;
    }
  }

  static User? getByPhone(String phone) {
    try {
      return users.firstWhere((u) => u.phoneNumber == phone);
    } catch (_) {
      return null;
    }
  }

  static List<User> getVerifiedUsers() {
    return users.where((u) => u.isVerified && u.isActive).toList();
  }

  static List<User> getAvailableExperts() {
    return users
        .where((u) => u.role == UserRole.expert && u.isVerified && u.isActive)
        .toList();
  }

  static List<User> getAvailableAgents() {
    return users
        .where((u) => u.role == UserRole.agent && u.isVerified && u.isActive)
        .toList();
  }

  static List<User> getAvailableSuppliers() {
    return users
        .where((u) => u.role == UserRole.supplier && u.isVerified && u.isActive)
        .toList();
  }
}
