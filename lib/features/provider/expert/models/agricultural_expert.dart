import 'expert_specialization.dart';

class Expert {
  final String id;
  final String fullName;
  final String professionalTitle;
  final String organization;
  final String description;
  final List<ExpertSpecialization> specializations;
  final String location;
  final String phoneNumber;
  final String email;
  final int yearsOfExperience;
  final bool isVerified;
  final bool isAvailable;
  final String? profileImageUrl;

  const Expert({
    required this.id,
    required this.fullName,
    required this.professionalTitle,
    required this.organization,
    required this.description,
    required this.specializations,
    required this.location,
    required this.phoneNumber,
    required this.email,
    required this.yearsOfExperience,
    this.isVerified = false,
    this.isAvailable = true,
    this.profileImageUrl,
  });

  Expert copyWith({
    String? id,
    String? fullName,
    String? professionalTitle,
    String? organization,
    String? description,
    List<ExpertSpecialization>? specializations,
    String? location,
    String? phoneNumber,
    String? email,
    int? yearsOfExperience,
    bool? isVerified,
    bool? isAvailable,
    String? profileImageUrl,
  }) {
    return Expert(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      professionalTitle: professionalTitle ?? this.professionalTitle,
      organization: organization ?? this.organization,
      description: description ?? this.description,
      specializations: specializations ?? this.specializations,
      location: location ?? this.location,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
      isVerified: isVerified ?? this.isVerified,
      isAvailable: isAvailable ?? this.isAvailable,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
    );
  }

  bool hasSpecialization(ExpertSpecialization specialization) {
    return specializations.contains(specialization);
  }
}
