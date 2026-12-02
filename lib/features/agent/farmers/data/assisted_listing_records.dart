class AssistedListingRecord {
  final String id;
  final String agentId;
  final String farmerId;
  final String productId;
  final DateTime consentRecordedAt;

  const AssistedListingRecord({
    required this.id,
    required this.agentId,
    required this.farmerId,
    required this.productId,
    required this.consentRecordedAt,
  });
}

class DemoAssistedListingRecords {
  DemoAssistedListingRecords._();

  static final List<AssistedListingRecord> records = [];
}
