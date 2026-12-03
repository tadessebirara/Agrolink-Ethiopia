import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/features/authentication/data/auth_provider.dart';
import 'package:mobile_app/features/marketplace/presentation/pages/marketplace_orders_page.dart';
import 'package:mobile_app/features/marketplace/presentation/pages/products_page.dart';
import 'package:mobile_app/features/marketplace/presentation/providers/marketplace_order_provider.dart';
import 'package:mobile_app/features/marketplace/presentation/providers/product_provider.dart';
import 'package:mobile_app/features/provider/expert/presentation/pages/my_consultations_page.dart';
import 'package:mobile_app/features/provider/expert/presentation/pages/my_expert_questions_page.dart';

class ProviderHomePage extends ConsumerWidget {
  const ProviderHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final role = user?.role;
    final products = ref.watch(productProvider).products;
    final orderState = ref.watch(marketplaceOrdersProvider);
    final ownListings = products
        .where((item) => item.farmerId == user?.id)
        .length;
    final isExpert = role?.isExpert ?? false;
    final isSupplier = role?.isSupplier ?? false;
    final isTrader = role?.isTrader ?? false;
    final orderView = isSupplier
        ? OrdersView.seller
        : isTrader
        ? OrdersView.trader
        : OrdersView.buyer;
    final orders = orderState.orders.where((order) {
      if (isSupplier) return order.sellerId == user?.id;
      if (isTrader) {
        return order.sellerId == user?.id || order.buyerId == user?.id;
      }
      return order.buyerId == user?.id;
    }).length;

    final title = isExpert
        ? 'Expert workspace'
        : isSupplier
        ? 'Supplier workspace'
        : 'Trader workspace';
    final subtitle = isExpert
        ? 'Review farmer requests and keep your consultation work moving.'
        : isSupplier
        ? 'Maintain listings and respond to customer requests.'
        : 'Manage your listings and track purchase requests.';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primaryDark, AppColors.primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Hello${user == null ? '' : ', ${user.fullName.split(' ').first}'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Colors.white.withValues(alpha: .8),
                              ),
                        ),
                      ),
                      Icon(
                        isExpert
                            ? Icons.science_outlined
                            : isSupplier
                            ? Icons.storefront_outlined
                            : Icons.local_shipping_outlined,
                        color: Colors.white.withValues(alpha: .9),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: .9),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (isExpert)
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      label: 'Consultation requests',
                      value: 'Open workspace',
                      icon: Icons.calendar_month_outlined,
                      onTap: () => _open(context, const MyConsultationsPage()),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryCard(
                      label: 'Farmer questions',
                      value: 'Open inbox',
                      icon: Icons.question_answer_outlined,
                      onTap: () =>
                          _open(context, const MyExpertQuestionsPage()),
                    ),
                  ),
                ],
              )
            else
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      label: 'Your listings',
                      value: '$ownListings',
                      icon: Icons.inventory_2_outlined,
                      onTap: () => _open(context, const ProductsPage()),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryCard(
                      label: isSupplier
                          ? 'Received requests'
                          : isTrader
                          ? 'My trades'
                          : 'My requests',
                      value: '$orders',
                      icon: Icons.receipt_long_outlined,
                      onTap: () => _open(
                        context,
                        MarketplaceOrdersPage(view: orderView),
                      ),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 24),
            Text(
              'Quick actions',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            if (isExpert) ...[
              _ActionTile(
                icon: Icons.question_answer_outlined,
                title: 'Answer farmer questions',
                subtitle: 'Open questions assigned to your expert profile.',
                onTap: () => _open(context, const MyExpertQuestionsPage()),
              ),
              _ActionTile(
                icon: Icons.calendar_month_outlined,
                title: 'Manage consultations',
                subtitle: 'Accept requests and update their demo status.',
                onTap: () => _open(context, const MyConsultationsPage()),
              ),
            ] else ...[
              _ActionTile(
                icon: Icons.add_business_outlined,
                title: 'Manage listings',
                subtitle: 'Create a product listing for this demo account.',
                onTap: () => _open(context, const ProductsPage()),
              ),
              _ActionTile(
                icon: Icons.receipt_long_outlined,
                title: isSupplier
                    ? 'Review incoming requests'
                    : isTrader
                    ? 'Review my trades'
                    : 'Track requests',
                subtitle: 'See permitted status changes for demo requests.',
                onTap: () =>
                    _open(context, MarketplaceOrdersPage(view: orderView)),
              ),
            ],
            const SizedBox(height: 12),
            const Text(
              'Listings, replies, and order states are local demo data. This app does not process payments or contact real users.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(height: 10),
            Text(value, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 3),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    ),
  );
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: AppColors.primaryLight,
        foregroundColor: AppColors.primary,
        child: Icon(icon),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
    ),
  );
}
