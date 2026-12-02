import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/demo_expert_repository.dart';
import '../../domain/expert_repository.dart';
import '../../models/agricultural_expert.dart';

final expertRepositoryProvider = Provider<ExpertRepository>(
  (ref) => DemoExpertRepository(),
);

final expertsProvider = FutureProvider<List<Expert>>((ref) {
  return ref.watch(expertRepositoryProvider).getAvailableExperts();
});
