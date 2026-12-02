import '../domain/expert_repository.dart';
import '../models/agricultural_expert.dart';
import 'demo_experts.dart';

class DemoExpertRepository implements ExpertRepository {
  @override
  Future<List<Expert>> getAvailableExperts() async =>
      List<Expert>.unmodifiable(DemoExperts.getAvailableExperts());
}
