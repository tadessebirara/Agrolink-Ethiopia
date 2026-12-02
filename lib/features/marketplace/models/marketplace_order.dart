enum OrderStatus {
  pending,
  accepted,
  processing,
  readyForDelivery,
  completed,
  cancelled;

  String get label => switch (this) {
    OrderStatus.pending => 'Pending',
    OrderStatus.accepted => 'Accepted',
    OrderStatus.processing => 'Processing',
    OrderStatus.readyForDelivery => 'Ready for delivery',
    OrderStatus.completed => 'Completed',
    OrderStatus.cancelled => 'Cancelled',
  };
}

class MarketplaceOrder {
  final String id;
  final String buyerId;
  final String buyerName;
  final String sellerId;
  final String sellerName;
  final String productId;
  final String productName;
  final double quantity;
  final String unit;
  final double unitPrice;
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? assistedByAgentId;
  final DateTime? farmerApprovalAt;

  const MarketplaceOrder({
    required this.id,
    required this.buyerId,
    required this.buyerName,
    required this.sellerId,
    required this.sellerName,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.assistedByAgentId,
    this.farmerApprovalAt,
  });

  double get total => quantity * unitPrice;

  MarketplaceOrder copyWith({OrderStatus? status, DateTime? updatedAt}) =>
      MarketplaceOrder(
        id: id,
        buyerId: buyerId,
        buyerName: buyerName,
        sellerId: sellerId,
        sellerName: sellerName,
        productId: productId,
        productName: productName,
        quantity: quantity,
        unit: unit,
        unitPrice: unitPrice,
        status: status ?? this.status,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        assistedByAgentId: assistedByAgentId,
        farmerApprovalAt: farmerApprovalAt,
      );
}
