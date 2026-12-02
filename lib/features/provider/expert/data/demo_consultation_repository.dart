import '../domain/consultation_repository.dart';
import '../models/expert_consultation.dart';
import 'demo_consultations.dart';

class DemoConsultationRepository implements ConsultationRepository {
  @override
  List<ExpertConsultation> getConsultations() =>
      List<ExpertConsultation>.unmodifiable(DemoConsultations.consultations);

  @override
  ExpertConsultation addConsultation(ExpertConsultation consultation) {
    if (DemoConsultations.consultations.any((item) => item.id == consultation.id)) {
      throw StateError('Consultation already exists.');
    }
    DemoConsultations.consultations.insert(0, consultation);
    return consultation;
  }

  @override
  ExpertConsultation updateConsultation(ExpertConsultation consultation) {
    final index = DemoConsultations.consultations.indexWhere(
      (item) => item.id == consultation.id,
    );
    if (index < 0) throw StateError('Consultation not found.');
    DemoConsultations.consultations[index] = consultation;
    return consultation;
  }
}
