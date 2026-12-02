import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/demo_agent_farmer_repository.dart';
import '../../domain/agent_farmer_repository.dart';
import '../../models/agent_farmer.dart';

final agentFarmerRepositoryProvider = Provider<AgentFarmerRepository>(
  (ref) => DemoAgentFarmerRepository(),
);

class AgentFarmerState {
  final List<AgentFarmer> farmers;
  final bool isLoading;
  final String? error;

  const AgentFarmerState({
    this.farmers = const [],
    this.isLoading = false,
    this.error,
  });

  AgentFarmerState copyWith({
    List<AgentFarmer>? farmers,
    bool? isLoading,
    String? error,
  }) => AgentFarmerState(
    farmers: farmers ?? this.farmers,
    isLoading: isLoading ?? this.isLoading,
    error: error,
  );
}

class AgentFarmerNotifier extends StateNotifier<AgentFarmerState> {
  final AgentFarmerRepository _repository;

  AgentFarmerNotifier(this._repository) : super(const AgentFarmerState());

  Future<void> loadAssigned(String agentId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      state = state.copyWith(
        farmers: await _repository.getAssignedFarmers(agentId),
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(isLoading: false, error: error.toString());
    }
  }

  Future<void> register(AgentFarmer farmer) async {
    try {
      final saved = await _repository.registerFarmer(farmer);
      state = state.copyWith(farmers: [saved, ...state.farmers], error: null);
    } catch (error) {
      state = state.copyWith(error: error.toString());
      rethrow;
    }
  }

  Future<void> update(AgentFarmer farmer) async {
    try {
      final saved = await _repository.updateFarmer(farmer);
      state = state.copyWith(
        farmers: [
          for (final item in state.farmers)
            if (item.id == saved.id) saved else item,
        ],
        error: null,
      );
    } catch (error) {
      state = state.copyWith(error: error.toString());
      rethrow;
    }
  }
}

final agentFarmersProvider =
    StateNotifierProvider<AgentFarmerNotifier, AgentFarmerState>(
      (ref) => AgentFarmerNotifier(ref.watch(agentFarmerRepositoryProvider)),
    );
