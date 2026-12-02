import '../models/expert_question.dart';

abstract interface class ExpertQuestionRepository {
  List<ExpertQuestion> getQuestions();

  ExpertQuestion addQuestion(ExpertQuestion question);

  ExpertQuestion updateQuestion(ExpertQuestion question);
}
