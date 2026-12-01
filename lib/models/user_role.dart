enum UserRole {
  farmer,
  buyer,
  agent,
  supplier,
  trader,
  expert;

  String get label {
    switch (this) {
      case UserRole.farmer: return 'Farmer';
      case UserRole.buyer: return 'Buyer';
      case UserRole.agent: return 'Agent';
      case UserRole.supplier: return 'Supplier';
      case UserRole.trader: return 'Trader';
      case UserRole.expert: return 'Expert';
    }
  }

  /// Groups suppliers, traders, and experts into the "Provider" dashboard
  bool get isProvider =>
      this == UserRole.supplier ||
      this == UserRole.trader ||
      this == UserRole.expert;

  List<String> get permissions {
    switch (this) {
      case UserRole.farmer: return ['create_product', 'chat', 'order'];
      case UserRole.buyer: return ['browse', 'order', 'chat'];
      case UserRole.agent: return ['assist_farmer', 'chat'];
      case UserRole.supplier:
      case UserRole.trader:
      case UserRole.expert: return ['offer_service', 'chat'];
    }
  }

  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
      (r) => r.name.toLowerCase() == value.toLowerCase(),
      orElse: () => UserRole.buyer,
    );
  }
}
