import '../models/agent_farmer.dart';

abstract interface class AgentFarmerRepository {
  Future<List<AgentFarmer>> getAssignedFarmers(String agentId);

  Future<AgentFarmer> registerFarmer(AgentFarmer farmer);

  Future<AgentFarmer> updateFarmer(AgentFarmer farmer);
}
