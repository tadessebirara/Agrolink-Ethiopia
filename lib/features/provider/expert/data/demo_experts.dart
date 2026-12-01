import '../models/agricultural_expert.dart';
import '../models/expert_specialization.dart';

class DemoExperts {
  DemoExperts._();

  static const List<Expert> experts = [
    Expert(
      id: 'EXP001',
      fullName: 'Abebe Mekonnen',
      professionalTitle: 'Crop Production Specialist',
      organization: 'Demo Agricultural Research Center',
      description:
          'Provides guidance on crop production, improved farming '
          'practices, and agricultural productivity.',
      specializations: [
        ExpertSpecialization.cropProduction,
        ExpertSpecialization.soilScience,
      ],
      location: 'Bahir Dar',
      phoneNumber: 'Demo contact not available',
      email: 'Demo email not available',
      yearsOfExperience: 8,
      isVerified: true,
      isAvailable: true,
    ),
    Expert(
      id: 'EXP002',
      fullName: 'Mekdes Tadesse',
      professionalTitle: 'Plant Health Specialist',
      organization: 'Demo Agricultural Research Center',
      description:
          'Supports farmers with plant disease identification '
          'and crop health management.',
      specializations: [
        ExpertSpecialization.plantPathology,
        ExpertSpecialization.cropProduction,
      ],
      location: 'Addis Ababa',
      phoneNumber: 'Demo contact not available',
      email: 'Demo email not available',
      yearsOfExperience: 6,
      isVerified: true,
      isAvailable: true,
    ),
    Expert(
      id: 'EXP003',
      fullName: 'Dawit Alemu',
      professionalTitle: 'Animal Health Specialist',
      organization: 'Demo Veterinary Service Center',
      description:
          'Provides professional guidance on livestock health '
          'and animal disease prevention.',
      specializations: [
        ExpertSpecialization.animalHealth,
        ExpertSpecialization.animalProduction,
      ],
      location: 'Hawassa',
      phoneNumber: 'Demo contact not available',
      email: 'Demo email not available',
      yearsOfExperience: 10,
      isVerified: true,
      isAvailable: true,
    ),
    Expert(
      id: 'EXP004',
      fullName: 'Hana Getachew',
      professionalTitle: 'Horticulture Specialist',
      organization: 'Demo Horticultural Development Center',
      description:
          'Supports farmers in vegetable, fruit, and horticultural '
          'production.',
      specializations: [
        ExpertSpecialization.horticulture,
        ExpertSpecialization.fruitProduction,
      ],
      location: 'Jimma',
      phoneNumber: 'Demo contact not available',
      email: 'Demo email not available',
      yearsOfExperience: 5,
      isVerified: false,
      isAvailable: true,
    ),
    Expert(
      id: 'EXP005',
      fullName: 'Samuel Bekele',
      professionalTitle: 'Irrigation Specialist',
      organization: 'Demo Water and Agriculture Center',
      description:
          'Provides guidance on irrigation systems, water '
          'management, and efficient agricultural water use.',
      specializations: [
        ExpertSpecialization.irrigation,
        ExpertSpecialization.agriculturalEngineering,
      ],
      location: 'Adama',
      phoneNumber: 'Demo contact not available',
      email: 'Demo email not available',
      yearsOfExperience: 9,
      isVerified: true,
      isAvailable: false,
    ),
    Expert(
      id: 'EXP006',
      fullName: 'Rahel Worku',
      professionalTitle: 'Poultry Production Specialist',
      organization: 'Demo Livestock Development Center',
      description:
          'Provides guidance on poultry production, farm management, '
          'and beekeeping practices.',
      specializations: [
        ExpertSpecialization.poultryProduction,
        ExpertSpecialization.beekeeping,
      ],
      location: 'Gondar',
      phoneNumber: 'Demo contact not available',
      email: 'Demo email not available',
      yearsOfExperience: 7,
      isVerified: false,
      isAvailable: true,
    ),
  ];

  static List<Expert> getAvailableExperts() {
    return experts.where((expert) => expert.isAvailable).toList();
  }

  static List<Expert> getVerifiedExperts() {
    return experts.where((expert) => expert.isVerified).toList();
  }

  static List<Expert> getBySpecialization(ExpertSpecialization specialization) {
    return experts
        .where((expert) => expert.hasSpecialization(specialization))
        .toList();
  }

  static List<Expert> search(String query) {
    final normalizedQuery = query.trim().toLowerCase();

    if (normalizedQuery.isEmpty) {
      return experts;
    }

    return experts.where((expert) {
      return expert.fullName.toLowerCase().contains(normalizedQuery) ||
          expert.professionalTitle.toLowerCase().contains(normalizedQuery) ||
          expert.organization.toLowerCase().contains(normalizedQuery) ||
          expert.location.toLowerCase().contains(normalizedQuery) ||
          expert.specializations.any(
            (specialization) =>
                specialization.label.toLowerCase().contains(normalizedQuery),
          );
    }).toList();
  }
}
