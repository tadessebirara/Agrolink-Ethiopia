import '../models/expert_question.dart';

class DemoExpertQuestions {
  DemoExpertQuestions._();

  static final List<ExpertQuestion> questions = [
    ExpertQuestion(
      id: 'question-001',
      farmerId: 'farmer-001',
      expertId: 'expert-001',
      expertName: 'Abebe Mekonnen',
      subject: 'Yellow leaves on maize plants',
      description:
          'My maize plants have developed yellow leaves. '
          'I would like advice about possible causes and solutions.',
      issueType: 'Crop Production',
      status: ExpertQuestionStatus.pending,
      createdAt: DateTime(2026, 10, 28),
    ),
    ExpertQuestion(
      id: 'question-002',
      farmerId: 'farmer-001',
      expertId: 'expert-002',
      expertName: 'Mekdes Tadesse',
      subject: 'Pest problem in tomato plants',
      description:
          'I have noticed insects damaging my tomato plants. '
          'Please help me understand the problem.',
      issueType: 'Pest Problem',
      status: ExpertQuestionStatus.inProgress,
      createdAt: DateTime(2026, 10, 29),
    ),
    ExpertQuestion(
      id: 'question-003',
      farmerId: 'farmer-001',
      expertId: 'expert-003',
      expertName: 'Dawit Alemu',
      subject: 'Animal feeding advice',
      description:
          'I need guidance about suitable feeding practices '
          'for my livestock.',
      issueType: 'Animal Health',
      status: ExpertQuestionStatus.answered,
      createdAt: DateTime(2026, 10, 25),
      expertResponse:
          'Please provide balanced feed and ensure clean drinking water. '
          'Consult a local animal health professional for advice specific '
          'to your livestock.',
      answeredAt: DateTime(2026, 10, 26),
    ),
    ExpertQuestion(
      id: 'question-004',
      farmerId: 'farmer-001',
      expertId: 'expert-004',
      expertName: 'Hana Getachew',
      subject: 'Avocado production guidance',
      description:
          'I want to improve avocado production on my farm. '
          'What basic practices should I follow?',
      issueType: 'Crop Production',
      status: ExpertQuestionStatus.closed,
      createdAt: DateTime(2026, 10, 20),
      expertResponse:
          'Consider suitable varieties, proper spacing, soil management, '
          'and appropriate irrigation.',
      answeredAt: DateTime(2026, 10, 22),
    ),
  ];

  static List<ExpertQuestion> getAll() {
    return List.unmodifiable(questions);
  }

  static List<ExpertQuestion> getByFarmer(String farmerId) {
    return questions
        .where((question) => question.farmerId == farmerId)
        .toList();
  }

  static List<ExpertQuestion> getByStatus(ExpertQuestionStatus status) {
    return questions.where((question) => question.status == status).toList();
  }
}
