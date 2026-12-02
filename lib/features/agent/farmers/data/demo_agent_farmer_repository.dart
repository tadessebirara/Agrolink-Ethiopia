import '../domain/agent_farmer_repository.dart';
import '../models/agent_farmer.dart';

class DemoAgentFarmerRepository implements AgentFarmerRepository {
  final List<AgentFarmer> _farmers = [
    AgentFarmer(
      id: 'FAR001',
      agentId: 'AGT001',
      fullName: 'Abebe Kebede',
      phoneNumber: '+251911234567',
      location: 'Bahir Dar, Amhara',
      farmName: 'Abebe Family Farm',
      farmSizeHectares: '2.5',
      crops: const ['Teff', 'Maize'],
      registeredAt: DateTime(2026, 10, 28),
      consentRecordedAt: DateTime(2026, 10, 28),
    ),
    AgentFarmer(
      id: 'FAR003',
      agentId: 'AGT001',
      fullName: 'Dawit Tesfaye',
      phoneNumber: '+251933456789',
      location: 'Adama, Oromia',
      farmName: 'Tesfaye Vegetable Farm',
      farmSizeHectares: '1.2',
      crops: const ['Tomato', 'Onion'],
      registeredAt: DateTime(2026, 11, 2),
      consentRecordedAt: DateTime(2026, 11, 2),
      supportStatus: 'Needs follow-up',
    ),
    AgentFarmer(
      id: 'FAR002',
      agentId: 'AGT002',
      fullName: 'Mekdes Alemu',
      phoneNumber: '+251922345678',
      location: 'Hawassa, Sidama',
      farmName: 'Mekdes Organic Farm',
      farmSizeHectares: '3',
      crops: const ['Coffee', 'Avocado'],
      registeredAt: DateTime(2026, 11, 6),
      consentRecordedAt: DateTime(2026, 11, 6),
    ),
  ];

  @override
  Future<List<AgentFarmer>> getAssignedFarmers(String agentId) async =>
      List.unmodifiable(_farmers.where((farmer) => farmer.agentId == agentId));

  @override
  Future<AgentFarmer> registerFarmer(AgentFarmer farmer) async {
    if (farmer.consentRecordedAt.isAfter(DateTime.now())) {
      throw ArgumentError('Consent date cannot be in the future.');
    }
    if (_farmers.any((item) => item.phoneNumber == farmer.phoneNumber)) {
      throw StateError(
        'A farmer with this phone number is already registered.',
      );
    }
    _farmers.insert(0, farmer);
    return farmer;
  }

  @override
  Future<AgentFarmer> updateFarmer(AgentFarmer farmer) async {
    final index = _farmers.indexWhere(
      (item) => item.id == farmer.id && item.agentId == farmer.agentId,
    );
    if (index < 0) throw StateError('Assigned farmer was not found.');
    _farmers[index] = farmer;
    return farmer;
  }
}
