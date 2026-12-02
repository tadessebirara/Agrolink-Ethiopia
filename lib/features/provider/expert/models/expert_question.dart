enum ExpertQuestionStatus { pending, inProgress, answered, closed }

extension ExpertQuestionStatusExtension on ExpertQuestionStatus {
  String get label {
    switch (this) {
      case ExpertQuestionStatus.pending:
        return 'Pending';
      case ExpertQuestionStatus.inProgress:
        return 'In Progress';
      case ExpertQuestionStatus.answered:
        return 'Answered';
      case ExpertQuestionStatus.closed:
        return 'Closed';
    }
  }
}

class ExpertQuestion {
  final String id;
  final String farmerId;
  final String expertId;
  final String expertName;
  final String subject;
  final String description;
  final String issueType;
  final ExpertQuestionStatus status;
  final DateTime createdAt;
  final String? expertResponse;
  final DateTime? answeredAt;
  final String? assistedByAgentId;
  final DateTime? farmerApprovalAt;

  const ExpertQuestion({
    required this.id,
    required this.farmerId,
    required this.expertId,
    required this.expertName,
    required this.subject,
    required this.description,
    required this.issueType,
    this.status = ExpertQuestionStatus.pending,
    required this.createdAt,
    this.expertResponse,
    this.answeredAt,
    this.assistedByAgentId,
    this.farmerApprovalAt,
  });

  ExpertQuestion copyWith({
    String? id,
    String? farmerId,
    String? expertId,
    String? expertName,
    String? subject,
    String? description,
    String? issueType,
    ExpertQuestionStatus? status,
    DateTime? createdAt,
    String? expertResponse,
    DateTime? answeredAt,
    String? assistedByAgentId,
    DateTime? farmerApprovalAt,
  }) {
    return ExpertQuestion(
      id: id ?? this.id,
      farmerId: farmerId ?? this.farmerId,
      expertId: expertId ?? this.expertId,
      expertName: expertName ?? this.expertName,
      subject: subject ?? this.subject,
      description: description ?? this.description,
      issueType: issueType ?? this.issueType,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      expertResponse: expertResponse ?? this.expertResponse,
      answeredAt: answeredAt ?? this.answeredAt,
      assistedByAgentId: assistedByAgentId ?? this.assistedByAgentId,
      farmerApprovalAt: farmerApprovalAt ?? this.farmerApprovalAt,
    );
  }
}
