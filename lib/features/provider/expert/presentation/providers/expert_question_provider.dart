import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/demo_expert_question_repository.dart';
import '../../domain/expert_question_repository.dart';
import '../../models/expert_question.dart';

final expertQuestionRepositoryProvider = Provider<ExpertQuestionRepository>(
  (ref) => DemoExpertQuestionRepository(),
);

class ExpertQuestionNotifier extends StateNotifier<List<ExpertQuestion>> {
  final ExpertQuestionRepository _repository;

  ExpertQuestionNotifier(this._repository)
    : super(_repository.getQuestions());

  ExpertQuestion add(ExpertQuestion question) {
    final created = _repository.addQuestion(question);
    state = _repository.getQuestions();
    return created;
  }

  ExpertQuestion update(ExpertQuestion question) {
    final updated = _repository.updateQuestion(question);
    state = _repository.getQuestions();
    return updated;
  }
}

final expertQuestionsProvider = StateNotifierProvider<
  ExpertQuestionNotifier,
  List<ExpertQuestion>
>((ref) => ExpertQuestionNotifier(ref.watch(expertQuestionRepositoryProvider)));
