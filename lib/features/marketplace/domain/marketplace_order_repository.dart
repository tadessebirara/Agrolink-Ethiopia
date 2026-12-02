import '../models/marketplace_order.dart';

abstract interface class MarketplaceOrderRepository {
  Future<List<MarketplaceOrder>> getOrders();

  Future<MarketplaceOrder> createOrder(MarketplaceOrder order);

  Future<MarketplaceOrder> updateStatus(String orderId, OrderStatus status);
}
