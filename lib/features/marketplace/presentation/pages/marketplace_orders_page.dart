import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../agent/farmers/presentation/providers/agent_farmer_provider.dart';
import '../../../agent/theme/agent_colors.dart';
import '../../../authentication/data/auth_provider.dart';
import '../../models/marketplace_order.dart';
import '../providers/marketplace_order_provider.dart';

enum OrdersView { buyer, seller, trader, agent }

class MarketplaceOrdersPage extends ConsumerWidget {
  final OrdersView view;

  const MarketplaceOrdersPage({super.key, required this.view});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final state = ref.watch(marketplaceOrdersProvider);
    final assistedFarmerIds = ref
        .watch(agentFarmersProvider)
        .farmers
        .map((farmer) => farmer.id)
        .toSet();
    final visibleOrders = state.orders.where((order) {
      if (user == null) return false;
      return switch (view) {
        OrdersView.buyer => order.buyerId == user.id,
        OrdersView.seller => order.sellerId == user.id,
        OrdersView.trader =>
          order.buyerId == user.id || order.sellerId == user.id,
        OrdersView.agent =>
          assistedFarmerIds.contains(order.buyerId) ||
              assistedFarmerIds.contains(order.sellerId),
      };
    }).toList();

    return Scaffold(
      backgroundColor: view == OrdersView.agent
          ? AgentColors.background
          : AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(switch (view) {
                    OrdersView.buyer => 'My requests',
                    OrdersView.seller => 'Received requests',
                    OrdersView.trader => 'My trades',
                    OrdersView.agent => 'Farmer requests',
                  }, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(switch (view) {
                    OrdersView.buyer => 'Track requests you sent to sellers.',
                    OrdersView.seller =>
                      'Review and update requests for your listings.',
                    OrdersView.trader =>
                      'Track requests you sent or received for your listings.',
                    OrdersView.agent =>
                      'Review requests created for the farmers you support.',
                  }, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            Expanded(
              child: state.isLoading && state.orders.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : state.error != null && state.orders.isEmpty
                  ? Center(
                      child: Text(
                        'Could not load demo requests: ${state.error}',
                      ),
                    )
                  : visibleOrders.isEmpty
                  ? _EmptyOrders(view: view)
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                      itemCount: visibleOrders.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) => _OrderCard(
                        order: visibleOrders[index],
                        currentUserId: view == OrdersView.agent
                            ? assistedFarmerIds.contains(
                                    visibleOrders[index].buyerId,
                                  )
                                  ? visibleOrders[index].buyerId
                                  : visibleOrders[index].sellerId
                            : user?.id ?? '',
                        onAdvance: () =>
                            _advanceOrder(context, ref, visibleOrders[index]),
                        onCancel: () =>
                            _cancelOrder(context, ref, visibleOrders[index]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _advanceOrder(
    BuildContext context,
    WidgetRef ref,
    MarketplaceOrder order,
  ) async {
    final next = switch (order.status) {
      OrderStatus.pending => OrderStatus.accepted,
      OrderStatus.accepted => OrderStatus.processing,
      OrderStatus.processing => OrderStatus.readyForDelivery,
      OrderStatus.readyForDelivery => OrderStatus.completed,
      OrderStatus.completed || OrderStatus.cancelled => null,
    };
    if (next == null) return;
    try {
      await ref
          .read(marketplaceOrdersProvider.notifier)
          .updateStatus(order.id, next);
    } catch (error) {
      if (context.mounted) _showMessage(context, error.toString());
    }
  }

  Future<void> _cancelOrder(
    BuildContext context,
    WidgetRef ref,
    MarketplaceOrder order,
  ) async {
    try {
      await ref
          .read(marketplaceOrdersProvider.notifier)
          .updateStatus(order.id, OrderStatus.cancelled);
    } catch (error) {
      if (context.mounted) _showMessage(context, error.toString());
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _OrderCard extends StatelessWidget {
  final MarketplaceOrder order;
  final String currentUserId;
  final VoidCallback onAdvance;
  final VoidCallback onCancel;

  const _OrderCard({
    required this.order,
    required this.currentUserId,
    required this.onAdvance,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final isBuyer = order.buyerId == currentUserId;
    final isSeller = order.sellerId == currentUserId;
    final nextLabel = switch (order.status) {
      OrderStatus.pending => 'Accept request',
      OrderStatus.accepted => 'Start processing',
      OrderStatus.processing => 'Ready for delivery',
      OrderStatus.readyForDelivery => 'Mark completed',
      OrderStatus.completed || OrderStatus.cancelled => null,
    };

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    order.productName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _StatusPill(status: order.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${order.quantity} ${order.unit} × ETB ${order.unitPrice.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              '${isBuyer ? 'Seller' : 'Buyer'}: ${isBuyer ? order.sellerName : order.buyerName}',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
            if (order.assistedByAgentId != null) ...[
              const SizedBox(height: 4),
              Text(
                'Requested with agent support · farmer approval recorded',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Estimated total: ETB ${order.total.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                if (isSeller && nextLabel != null)
                  TextButton(onPressed: onAdvance, child: Text(nextLabel)),
                if (isBuyer && order.status == OrderStatus.pending)
                  TextButton(onPressed: onCancel, child: const Text('Cancel')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final OrderStatus status;

  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      OrderStatus.pending => AppColors.warning,
      OrderStatus.accepted || OrderStatus.processing => AppColors.info,
      OrderStatus.readyForDelivery => AppColors.primary,
      OrderStatus.completed => AppColors.success,
      OrderStatus.cancelled => AppColors.error,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          status.label,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _EmptyOrders extends StatelessWidget {
  final OrdersView view;

  const _EmptyOrders({required this.view});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              switch (view) {
                OrdersView.buyer => Icons.shopping_bag_outlined,
                OrdersView.seller => Icons.inbox_outlined,
                OrdersView.trader => Icons.swap_horiz_outlined,
                OrdersView.agent => Icons.support_agent_outlined,
              },
              size: 48,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 12),
            Text(
              switch (view) {
                OrdersView.buyer => 'No purchase requests yet',
                OrdersView.seller => 'No requests for your listings yet',
                OrdersView.trader => 'No trade requests yet',
                OrdersView.agent => 'No farmer requests yet',
              },
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              view == OrdersView.agent
                  ? 'Requests you create with a farmer\'s approval will appear here.'
                  : 'Requests you create will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
