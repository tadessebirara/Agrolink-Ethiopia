import '../domain/expert_question_repository.dart';
import '../models/expert_question.dart';
import 'demo_expert_questions.dart';

class DemoExpertQuestionRepository implements ExpertQuestionRepository {
  @override
  List<ExpertQuestion> getQuestions() =>
      List<ExpertQuestion>.unmodifiable(DemoExpertQuestions.getAll());

  @override
  ExpertQuestion addQuestion(ExpertQuestion question) {
    if (DemoExpertQuestions.questions.any((item) => item.id == question.id)) {
      throw StateError('Question already exists.');
    }
    DemoExpertQuestions.questions.insert(0, question);
    return question;
  }

  @override
  ExpertQuestion updateQuestion(ExpertQuestion question) {
    final index = DemoExpertQuestions.questions.indexWhere(
      (item) => item.id == question.id,
    );
    if (index < 0) throw StateError('Question not found.');
    DemoExpertQuestions.questions[index] = question;
    return question;
  }
}
