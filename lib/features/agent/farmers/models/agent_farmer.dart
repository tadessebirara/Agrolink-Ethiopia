class AgentFarmer {
  final String id;
  final String agentId;
  final String fullName;
  final String phoneNumber;
  final String location;
  final String farmName;
  final String farmSizeHectares;
  final List<String> crops;
  final List<String> livestock;
  final DateTime registeredAt;
  final DateTime consentRecordedAt;
  final String supportStatus;

  const AgentFarmer({
    required this.id,
    required this.agentId,
    required this.fullName,
    required this.phoneNumber,
    required this.location,
    required this.farmName,
    this.farmSizeHectares = '',
    this.crops = const [],
    this.livestock = const [],
    required this.registeredAt,
    required this.consentRecordedAt,
    this.supportStatus = 'Active',
  });

  AgentFarmer copyWith({
    String? fullName,
    String? phoneNumber,
    String? location,
    String? farmName,
    String? farmSizeHectares,
    List<String>? crops,
    List<String>? livestock,
    String? supportStatus,
    DateTime? consentRecordedAt,
  }) => AgentFarmer(
    id: id,
    agentId: agentId,
    fullName: fullName ?? this.fullName,
    phoneNumber: phoneNumber ?? this.phoneNumber,
    location: location ?? this.location,
    farmName: farmName ?? this.farmName,
    farmSizeHectares: farmSizeHectares ?? this.farmSizeHectares,
    crops: crops ?? this.crops,
    livestock: livestock ?? this.livestock,
    registeredAt: registeredAt,
    consentRecordedAt: consentRecordedAt ?? this.consentRecordedAt,
    supportStatus: supportStatus ?? this.supportStatus,
  );
}
