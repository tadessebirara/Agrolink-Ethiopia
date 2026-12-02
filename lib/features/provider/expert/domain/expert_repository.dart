import '../models/agricultural_expert.dart';

abstract interface class ExpertRepository {
  Future<List<Expert>> getAvailableExperts();
}
