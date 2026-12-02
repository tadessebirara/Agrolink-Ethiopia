import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/demo_marketplace_order_repository.dart';
import '../../domain/marketplace_order_repository.dart';
import '../../models/farmer_product.dart';
import '../../models/marketplace_order.dart';

final marketplaceOrderRepositoryProvider = Provider<MarketplaceOrderRepository>(
  (ref) => DemoMarketplaceOrderRepository(),
);

class MarketplaceOrderState {
  final List<MarketplaceOrder> orders;
  final bool isLoading;
  final String? error;

  const MarketplaceOrderState({
    this.orders = const [],
    this.isLoading = false,
    this.error,
  });

  MarketplaceOrderState copyWith({
    List<MarketplaceOrder>? orders,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) => MarketplaceOrderState(
    orders: orders ?? this.orders,
    isLoading: isLoading ?? this.isLoading,
    error: clearError ? null : error ?? this.error,
  );
}

class MarketplaceOrderNotifier extends StateNotifier<MarketplaceOrderState> {
  final MarketplaceOrderRepository _repository;

  MarketplaceOrderNotifier(this._repository)
    : super(const MarketplaceOrderState(isLoading: true)) {
    _load();
  }

  Future<void> _load() async {
    try {
      final orders = await _repository.getOrders();
      state = state.copyWith(orders: orders, isLoading: false);
    } catch (error) {
      state = state.copyWith(isLoading: false, error: error.toString());
    }
  }

  Future<MarketplaceOrder> createRequest({
    required FarmerProduct product,
    required String buyerId,
    required String buyerName,
    required double quantity,
    String? assistedByAgentId,
    DateTime? farmerApprovalAt,
  }) async {
    if (buyerId.isEmpty || buyerName.trim().isEmpty) {
      throw ArgumentError('A signed-in demo buyer is required.');
    }
    if (product.farmerId == buyerId) {
      throw ArgumentError('You cannot request your own listing.');
    }
    if (product.availability == ProductAvailability.outOfStock ||
        quantity <= 0 ||
        quantity > product.quantity) {
      throw ArgumentError('Enter a quantity available in this listing.');
    }

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final now = DateTime.now();
      final order = MarketplaceOrder(
        id: 'ORD-${now.microsecondsSinceEpoch}',
        buyerId: buyerId,
        buyerName: buyerName,
        sellerId: product.farmerId,
        sellerName: product.farmerName,
        productId: product.id,
        productName: product.name,
        quantity: quantity,
        unit: product.unit,
        unitPrice: product.pricePerUnit,
        status: OrderStatus.pending,
        createdAt: now,
        updatedAt: now,
        assistedByAgentId: assistedByAgentId,
        farmerApprovalAt: farmerApprovalAt,
      );
      final created = await _repository.createOrder(order);
      state = state.copyWith(
        orders: [created, ...state.orders],
        isLoading: false,
      );
      return created;
    } catch (error) {
      state = state.copyWith(isLoading: false, error: error.toString());
      rethrow;
    }
  }

  Future<void> updateStatus(String orderId, OrderStatus status) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final updated = await _repository.updateStatus(orderId, status);
      state = state.copyWith(
        orders: [
          for (final order in state.orders)
            if (order.id == updated.id) updated else order,
        ],
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(isLoading: false, error: error.toString());
      rethrow;
    }
  }
}

final marketplaceOrdersProvider =
    StateNotifierProvider<MarketplaceOrderNotifier, MarketplaceOrderState>((
      ref,
    ) {
      return MarketplaceOrderNotifier(
        ref.watch(marketplaceOrderRepositoryProvider),
      );
    });
