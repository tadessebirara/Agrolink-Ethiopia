import '../models/expert_consultation.dart';

class DemoConsultations {
  DemoConsultations._();

  static final List<ExpertConsultation> consultations = [
    ExpertConsultation(
      id: 'CONS-001',
      farmerId: 'FAR001',
      farmerName: 'Abebe Kebede',
      expertId: 'EXP001',
      expertName: 'Abebe Mekonnen',
      topic: 'Maize crop health',
      description: 'Review yellowing leaves and recommended field practices.',
      requestedAt: DateTime(2026, 11, 20),
    ),
    ExpertConsultation(
      id: 'CONS-002',
      farmerId: 'FAR002',
      farmerName: 'Mekdes Alemu',
      expertId: 'EXP002',
      expertName: 'Mekdes Tadesse',
      topic: 'Coffee plant disease',
      description: 'Discuss prevention and treatment options for coffee rust.',
      requestedAt: DateTime(2026, 11, 22),
      status: ConsultationStatus.accepted,
    ),
  ];
}
