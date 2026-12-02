import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/demo_consultation_repository.dart';
import '../../domain/consultation_repository.dart';
import '../../models/expert_consultation.dart';

final consultationRepositoryProvider = Provider<ConsultationRepository>(
  (ref) => DemoConsultationRepository(),
);

class ConsultationNotifier extends StateNotifier<List<ExpertConsultation>> {
  final ConsultationRepository _repository;

  ConsultationNotifier(this._repository)
    : super(_repository.getConsultations());

  ExpertConsultation add(ExpertConsultation consultation) {
    final created = _repository.addConsultation(consultation);
    state = _repository.getConsultations();
    return created;
  }

  ExpertConsultation update(ExpertConsultation consultation) {
    final current = state.where((item) => item.id == consultation.id).firstOrNull;
    if (current == null) {
      throw ArgumentError('Consultation not found in demo data.');
    }
    if (!current.canMoveTo(consultation.status)) {
      throw StateError(
        'Consultation cannot move from ${current.status.label} to ${consultation.status.label}.',
      );
    }
    final updated = _repository.updateConsultation(consultation);
    state = _repository.getConsultations();
    return updated;
  }
}

final consultationsProvider = StateNotifierProvider<
  ConsultationNotifier,
  List<ExpertConsultation>
>((ref) => ConsultationNotifier(ref.watch(consultationRepositoryProvider)));
