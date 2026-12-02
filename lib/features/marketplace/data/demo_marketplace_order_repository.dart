import '../domain/marketplace_order_repository.dart';
import '../models/marketplace_order.dart';

class DemoMarketplaceOrderRepository implements MarketplaceOrderRepository {
  final List<MarketplaceOrder> _orders = [];

  @override
  Future<List<MarketplaceOrder>> getOrders() async =>
      List.unmodifiable(_orders);

  @override
  Future<MarketplaceOrder> createOrder(MarketplaceOrder order) async {
    _orders.insert(0, order);
    return order;
  }

  @override
  Future<MarketplaceOrder> updateStatus(
    String orderId,
    OrderStatus status,
  ) async {
    final index = _orders.indexWhere((order) => order.id == orderId);
    if (index < 0) throw StateError('Order not found.');

    final order = _orders[index];
    if (!_allowedTransition(order.status, status)) {
      throw StateError(
        'An order cannot move from ${order.status.label} to ${status.label}.',
      );
    }

    final updated = order.copyWith(status: status, updatedAt: DateTime.now());
    _orders[index] = updated;
    return updated;
  }

  bool _allowedTransition(OrderStatus from, OrderStatus to) {
    return switch (from) {
      OrderStatus.pending =>
        to == OrderStatus.accepted || to == OrderStatus.cancelled,
      OrderStatus.accepted =>
        to == OrderStatus.processing || to == OrderStatus.cancelled,
      OrderStatus.processing => to == OrderStatus.readyForDelivery,
      OrderStatus.readyForDelivery => to == OrderStatus.completed,
      OrderStatus.completed || OrderStatus.cancelled => false,
    };
  }
}
