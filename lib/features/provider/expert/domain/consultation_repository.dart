import '../models/expert_consultation.dart';

abstract interface class ConsultationRepository {
  List<ExpertConsultation> getConsultations();

  ExpertConsultation addConsultation(ExpertConsultation consultation);

  ExpertConsultation updateConsultation(ExpertConsultation consultation);
}
