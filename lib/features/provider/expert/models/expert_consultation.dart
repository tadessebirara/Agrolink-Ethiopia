enum ConsultationStatus { requested, accepted, scheduled, completed, cancelled }

extension ConsultationStatusLabel on ConsultationStatus {
  String get label => switch (this) {
    ConsultationStatus.requested => 'Requested',
    ConsultationStatus.accepted => 'Accepted',
    ConsultationStatus.scheduled => 'Scheduled',
    ConsultationStatus.completed => 'Completed',
    ConsultationStatus.cancelled => 'Cancelled',
  };
}

extension ConsultationStatusTransition on ExpertConsultation {
  bool canMoveTo(ConsultationStatus next) => switch (status) {
    ConsultationStatus.requested =>
      next == ConsultationStatus.accepted ||
          next == ConsultationStatus.cancelled,
    ConsultationStatus.accepted =>
      next == ConsultationStatus.scheduled ||
          next == ConsultationStatus.cancelled,
    ConsultationStatus.scheduled =>
      next == ConsultationStatus.completed ||
          next == ConsultationStatus.cancelled,
    ConsultationStatus.completed || ConsultationStatus.cancelled => false,
  };
}

class ExpertConsultation {
  final String id;
  final String farmerId;
  final String farmerName;
  final String expertId;
  final String expertName;
  final String topic;
  final String description;
  final DateTime requestedAt;
  final ConsultationStatus status;
  final String? assistedByAgentId;
  final DateTime? farmerApprovalAt;

  const ExpertConsultation({
    required this.id,
    required this.farmerId,
    required this.farmerName,
    required this.expertId,
    required this.expertName,
    required this.topic,
    required this.description,
    required this.requestedAt,
    this.status = ConsultationStatus.requested,
    this.assistedByAgentId,
    this.farmerApprovalAt,
  });

  ExpertConsultation copyWith({ConsultationStatus? status}) =>
      ExpertConsultation(
        id: id,
        farmerId: farmerId,
        farmerName: farmerName,
        expertId: expertId,
        expertName: expertName,
        topic: topic,
        description: description,
        requestedAt: requestedAt,
        status: status ?? this.status,
        assistedByAgentId: assistedByAgentId,
        farmerApprovalAt: farmerApprovalAt,
      );
}
