import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/services/agri_images.dart';
import '../../../../shared/models/user.dart';
import '../../../../shared/models/user_role.dart';
import '../../../../shared/data/demo_users.dart';
import '../../../../shared/widgets/agri_image.dart';
import '../../../../features/authentication/data/auth_provider.dart';
import '../../../../features/products/models/farmer_product.dart';
import '../../../../features/products/models/product_category.dart';
import '../../../../features/products/data/demo_products.dart';
import '../../../../features/chat/data/chat_provider.dart';

class SupplierDashboardPage extends ConsumerWidget {
  const SupplierDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final supplier = DemoUsers.getByRole(UserRole.supplier).firstOrNull;
    final chatState = ref.watch(chatProvider);
    final unreadMessages = chatState.conversations
        .where((c) => c.unreadCount > 0)
        .length;

    final businessName = user?.roleSpecificData['businessName'] as String? ??
        supplier?.roleSpecificData['businessName'] as String? ??
        'Your Business';
    final productCategories = (user?.roleSpecificData['productCategories'] as List<dynamic>?)?.cast<String>() ??
        (supplier?.roleSpecificData['productCategories'] as List<dynamic>?)?.cast<String>() ??
        <String>[];
    final deliveryAvailable = user?.roleSpecificData['deliveryAvailable'] as bool? ??
        supplier?.roleSpecificData['deliveryAvailable'] as bool? ??
        true;

    // Get supplier products from demo data (filtered by category match)
    final supplierProducts = DemoProducts.products
        .where((p) => productCategories.any((cat) => p.category.label.toLowerCase().contains(cat.toLowerCase())))
        .toList();

    final totalProducts = supplierProducts.length;
    final activeProducts = supplierProducts.where((p) => p.availability == ProductAvailability.available).length;
    final lowStockProducts = supplierProducts.where((p) => p.availability == ProductAvailability.limited).length;
    final outOfStockProducts = supplierProducts.where((p) => p.availability == ProductAvailability.outOfStock).length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: _buildHeader(context, user, supplier, unreadMessages),
            ),

            // Welcome / Business Overview
            SliverToBoxAdapter(
              child: _buildWelcomeSection(context, user, supplier, businessName),
            ),

            // Business Performance Overview
            SliverToBoxAdapter(
              child: _buildPerformanceCards(
                context,
                totalProducts: totalProducts,
                activeProducts: activeProducts,
                lowStockProducts: lowStockProducts,
                outOfStockProducts: outOfStockProducts,
                unreadMessages: unreadMessages,
              ),
            ),

            // Quick Business Actions
            SliverToBoxAdapter(
              child: _buildQuickActions(context, deliveryAvailable),
            ),

            // Featured Products / Product Performance
            if (supplierProducts.isNotEmpty)
              SliverToBoxAdapter(
                child: _buildFeaturedProducts(context, supplierProducts.take(4).toList()),
              ),

            // Business Improvement Recommendations
            SliverToBoxAdapter(
              child: _buildRecommendations(context, supplier, productCategories, supplierProducts),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: AppDimensions.spacing24)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    User? user,
    User? supplier,
    int unreadMessages,
  ) {
    final displayName = user?.fullName ?? supplier?.fullName ?? 'Supplier';
    final backgroundImageUrl = AgriImages.getSupplierTool(0);

    return AgriBackgroundImage(
      imageUrl: backgroundImageUrl,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.spacing20,
          AppDimensions.spacing16,
          AppDimensions.spacing20,
          AppDimensions.spacing16,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              UserRole.supplier.color.withValues(alpha: 0.9),
              UserRole.supplier.color.withValues(alpha: 0.7),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            // AgroLink Branding
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        UserRole.supplier.color,
                        UserRole.supplier.color.withValues(alpha: 0.7),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(AppDimensions.radius10),
                  ),
                  child: Icon(
                    UserRole.supplier.icon,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppDimensions.spacing10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'AgroLink',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                    ),
                    Text(
                      'Supplier Dashboard',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Colors.white70,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ),
              ],
            ),

          const Spacer(),

          // Notification Bell
          Stack(
            children: [
              IconButton(
                onPressed: () => _showNotifications(context),
                icon: Icon(
                  Icons.notifications_outlined,
                  color: AppColors.textSecondary,
                  size: 24,
                ),
                tooltip: 'Notifications',
              ),
              if (unreadMessages > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text(
                      unreadMessages > 9 ? '9+' : unreadMessages.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),

          // Profile Avatar
          GestureDetector(
            onTap: () => _openProfile(context),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: UserRole.supplier.lightColor,
              child: Text(
                (displayName.split(' ').first[0]).toUpperCase(),
                style: TextStyle(
                  color: UserRole.supplier.color,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
  }

  Widget _buildWelcomeSection(
    BuildContext context,
    User? user,
    User? supplier,
    String businessName,
  ) {
    final displayName = user?.fullName ?? supplier?.fullName ?? 'Supplier';
    final firstName = displayName.split(' ').first;
    final backgroundImageUrl = AgriImages.getSupplierFertilizer(0);

    return AgriBackgroundImage(
      imageUrl: backgroundImageUrl,
      height: 220,
      child: Container(
        margin: const EdgeInsets.all(AppDimensions.spacing20),
        padding: const EdgeInsets.all(AppDimensions.spacing20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              UserRole.supplier.color.withValues(alpha: 0.9),
              UserRole.supplier.color.withValues(alpha: 0.7),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppDimensions.radius20),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back, $firstName!',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                  ),
                const SizedBox(height: AppDimensions.spacing6),
                Text(
                  'Manage $businessName and track your agricultural supply business performance.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                ),
                const SizedBox(height: AppDimensions.spacing16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacing12,
                    vertical: AppDimensions.spacing6,
                  ),
                  decoration: BoxDecoration(
                    color: UserRole.supplier.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppDimensions.radius20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified,
                        size: 14,
                        color: UserRole.supplier.color,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Verified Supplier',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: UserRole.supplier.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: UserRole.supplier.lightColor,
              borderRadius: BorderRadius.circular(AppDimensions.radius16),
            ),
            child: Icon(
              Icons.storefront_rounded,
              color: UserRole.supplier.color,
              size: 40,
            ),
          ),
],
      ),
    ),
  );
  }

  Widget _buildPerformanceCards(
    BuildContext context, {
    required int totalProducts,
    required int activeProducts,
    required int lowStockProducts,
    required int outOfStockProducts,
    required int unreadMessages,
  }) {
    final metrics = [
      _MetricCardData(
        icon: Icons.inventory_2_rounded,
        value: totalProducts.toString(),
        label: 'Total Products',
        subtitle: '$activeProducts active',
        color: AppColors.primary,
        trend: '+12%',
        trendPositive: true,
      ),
      _MetricCardData(
        icon: Icons.check_circle_rounded,
        value: activeProducts.toString(),
        label: 'Active Listings',
        subtitle: 'Visible to buyers',
        color: AppColors.success,
        trend: '+5%',
        trendPositive: true,
      ),
      _MetricCardData(
        icon: Icons.warning_amber_rounded,
        value: lowStockProducts.toString(),
        label: 'Low Stock',
        subtitle: 'Needs restocking',
        color: AppColors.warning,
        trend: lowStockProducts > 0 ? 'Action needed' : 'All stocked',
        trendPositive: lowStockProducts == 0,
      ),
      _MetricCardData(
        icon: Icons.chat_bubble_outline_rounded,
        value: unreadMessages.toString(),
        label: 'New Messages',
        subtitle: 'From customers',
        color: AppColors.info,
        trend: unreadMessages > 0 ? 'Tap to view' : 'All caught up',
        trendPositive: unreadMessages == 0,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.spacing20,
        AppDimensions.spacing8,
        AppDimensions.spacing20,
        AppDimensions.spacing16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Business Overview',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
          ),
          const SizedBox(height: AppDimensions.spacing16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: AppDimensions.spacing12,
              crossAxisSpacing: AppDimensions.spacing12,
              childAspectRatio: 1.15,
            ),
            itemCount: metrics.length,
            itemBuilder: (context, index) {
              return _buildMetricCard(context, metrics[index]);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(BuildContext context, _MetricCardData data) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacing16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radius16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: data.color.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: data.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppDimensions.radius10),
                ),
                child: Icon(data.icon, color: data.color, size: 20),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: data.trendPositive
                      ? AppColors.success.withValues(alpha: 0.1)
                      : AppColors.warning.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppDimensions.radius8),
                ),
                child: Text(
                  data.trend,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: data.trendPositive ? AppColors.success : AppColors.warning,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacing12),
          Text(
            data.value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            data.label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            data.subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, bool deliveryAvailable) {
    final actions = [
      _QuickAction(
        icon: Icons.add_box_rounded,
        title: 'Add Product',
        subtitle: 'Create new listing',
        color: UserRole.supplier.color,
        onTap: () => _navigateToProducts(context),
      ),
      _QuickAction(
        icon: Icons.inventory_rounded,
        title: 'Manage Products',
        subtitle: 'Edit & update listings',
        color: AppColors.primary,
        onTap: () => _navigateToProducts(context),
      ),
      _QuickAction(
        icon: Icons.receipt_long_rounded,
        title: 'View Orders',
        subtitle: 'Track & fulfill orders',
        color: AppColors.info,
        onTap: () => _navigateToOrders(context),
      ),
      _QuickAction(
        icon: Icons.chat_rounded,
        title: 'Customer Messages',
        subtitle: 'Reply to inquiries',
        color: AppColors.success,
        onTap: () => _navigateToMessages(context),
      ),
      _QuickAction(
        icon: deliveryAvailable ? Icons.local_shipping_rounded : Icons.local_shipping_outlined,
        title: deliveryAvailable ? 'Delivery Active' : 'Enable Delivery',
        subtitle: deliveryAvailable ? 'Serving 4 regions' : 'Expand your reach',
        color: deliveryAvailable ? AppColors.success : AppColors.textSecondary,
        onTap: () => _showDeliverySettings(context),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.spacing20,
        AppDimensions.spacing8,
        AppDimensions.spacing20,
        AppDimensions.spacing16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
          ),
          const SizedBox(height: AppDimensions.spacing16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: AppDimensions.spacing10,
              crossAxisSpacing: AppDimensions.spacing10,
              childAspectRatio: 1.05,
            ),
            itemCount: actions.length,
            itemBuilder: (context, index) {
              return _buildActionCard(context, actions[index]);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, _QuickAction action) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: action.onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radius16),
        child: Container(
          padding: const EdgeInsets.all(AppDimensions.spacing14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radius16),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: action.color.withValues(alpha: 0.06),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: action.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppDimensions.radius12),
                ),
                child: Icon(action.icon, color: action.color, size: 24),
              ),
              const SizedBox(height: AppDimensions.spacing10),
              Text(
                action.title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                action.subtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturedProducts(BuildContext context, List<FarmerProduct> products) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.spacing20,
        AppDimensions.spacing8,
        AppDimensions.spacing20,
        AppDimensions.spacing16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Your Products',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                ),
              ),
              TextButton(
                onPressed: () => _navigateToProducts(context),
                child: Text(
                  'Manage All',
                  style: TextStyle(
                    color: UserRole.supplier.color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacing12),
          SizedBox(
            height: 250,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: products.length,
              padding: const EdgeInsets.only(right: AppDimensions.spacing20),
              itemBuilder: (context, index) {
                return Container(
                  width: 220,
                  margin: EdgeInsets.only(
                    left: index == 0 ? 0 : AppDimensions.spacing12,
                  ),
                  child: _buildProductCard(context, products[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, FarmerProduct product) {
    final isLowStock = product.availability == ProductAvailability.limited;
    final isOutOfStock = product.availability == ProductAvailability.outOfStock;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radius16),
        side: BorderSide(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image Placeholder
          Container(
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(
              color: UserRole.supplier.lightColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppDimensions.radius16),
              ),
            ),
            child: Stack(
              children: [
                Center(
                  child: Icon(
                    _getCategoryIcon(product.category),
                    color: UserRole.supplier.color.withValues(alpha: 0.3),
                    size: 48,
                  ),
                ),
                Positioned(
                  top: AppDimensions.spacing8,
                  right: AppDimensions.spacing8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isOutOfStock
                          ? AppColors.error
                          : isLowStock
                              ? AppColors.warning
                              : AppColors.success,
                      borderRadius: BorderRadius.circular(AppDimensions.radius20),
                    ),
                    child: Text(
                      product.availability.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppDimensions.spacing12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  product.category.label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                const SizedBox(height: AppDimensions.spacing8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ETB ${_formatPrice(product.pricePerUnit)}/${product.unit}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: UserRole.supplier.color,
                          ),
                    ),
                    Text(
                      'Qty: ${product.quantity.toStringAsFixed(0)} ${product.unit}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendations(
    BuildContext context,
    User? supplier,
    List<String> productCategories,
    List<FarmerProduct> supplierProducts,
  ) {
    final recommendations = <_Recommendation>[];

    if (supplier?.roleSpecificData['description'] == null ||
        (supplier?.roleSpecificData['description'] as String).isEmpty) {
      recommendations.add(_Recommendation(
        icon: Icons.business_rounded,
        title: 'Complete Business Profile',
        subtitle: 'Add description to attract more customers',
        actionText: 'Edit Profile',
        color: AppColors.info,
        onTap: () => _showEditProfile(context),
      ));
    }

    if (productCategories.length < 3) {
      recommendations.add(_Recommendation(
        icon: Icons.category_rounded,
        title: 'Expand Product Categories',
        subtitle: 'Offer more variety to reach more buyers',
        actionText: 'Add Category',
        color: UserRole.supplier.color,
        onTap: () => _navigateToProducts(context),
      ));
    }

    if (supplierProducts.any((p) => p.imageUrl == null)) {
      recommendations.add(_Recommendation(
        icon: Icons.image_rounded,
        title: 'Add Product Images',
        subtitle: 'Products with images get 3x more views',
        actionText: 'Update Products',
        color: AppColors.warning,
        onTap: () => _navigateToProducts(context),
      ));
    }

    if (supplierProducts.any((p) => p.availability == ProductAvailability.outOfStock)) {
      recommendations.add(_Recommendation(
        icon: Icons.inventory_rounded,
        title: 'Update Stock Status',
        subtitle: 'Keep availability accurate for customers',
        actionText: 'Manage Stock',
        color: AppColors.error,
        onTap: () => _navigateToProducts(context),
      ));
    }

    if (recommendations.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.spacing20,
        AppDimensions.spacing8,
        AppDimensions.spacing20,
        AppDimensions.spacing16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                color: AppColors.warning,
                size: 22,
              ),
              const SizedBox(width: AppDimensions.spacing8),
              Text(
                'Improve Your Storefront',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacing16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: recommendations.length,
            separatorBuilder: (context, index) => const SizedBox(height: AppDimensions.spacing10),
            itemBuilder: (context, index) {
              return _buildRecommendationCard(context, recommendations[index]);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationCard(BuildContext context, _Recommendation rec) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacing16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radius16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: rec.color.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: rec.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppDimensions.radius12),
            ),
            child: Icon(rec.icon, color: rec.color, size: 24),
          ),
          const SizedBox(width: AppDimensions.spacing12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rec.title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  rec.subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: rec.onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: rec.color,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radius10),
              ),
              minimumSize: const Size(0, 36),
            ),
            child: Text(
              rec.actionText,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(ProductCategory category) {
    switch (category) {
      case ProductCategory.cereals:
      case ProductCategory.pulses:
      case ProductCategory.oilseeds:
        return Icons.grass_rounded;
      case ProductCategory.vegetables:
        return Icons.eco_rounded;
      case ProductCategory.fruits:
        return Icons.apple_rounded;
      case ProductCategory.coffee:
        return Icons.coffee_rounded;
      case ProductCategory.livestock:
      case ProductCategory.poultry:
      case ProductCategory.dairy:
        return Icons.pets_rounded;
      case ProductCategory.honey:
        return Icons.local_cafe_rounded;
      case ProductCategory.spices:
        return Icons.local_fire_department_rounded;
      default:
        return Icons.inventory_2_rounded;
    }
  }

  String _formatPrice(double price) {
    if (price >= 1000) {
      return '${(price / 1000).toStringAsFixed(price % 1000 == 0 ? 0 : 1)}K';
    }
    return price.toStringAsFixed(0);
  }

  void _showNotifications(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Notifications feature coming soon'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
      ),
    );
  }

  void _openProfile(BuildContext context) {
    Navigator.pushNamed(context, '/profile');
  }

  void _navigateToProducts(BuildContext context) {
    // The parent RoleBasedMainPage handles tab navigation
    // We can use a callback or state management to switch tabs
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Navigate to Products tab'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
      ),
    );
  }

  void _navigateToOrders(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Navigate to Orders tab'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
      ),
    );
  }

  void _navigateToMessages(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Navigate to Messages tab'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
      ),
    );
  }

  void _showDeliverySettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppDimensions.spacing24),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radius24),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Delivery Settings',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: AppDimensions.spacing16),
            ListTile(
              leading: Icon(Icons.local_shipping_rounded, color: UserRole.supplier.color),
              title: const Text('Delivery Available'),
              trailing: Switch(
                value: true,
                onChanged: (value) {},
                activeThumbColor: UserRole.supplier.color,
              ),
            ),
            ListTile(
              leading: Icon(Icons.location_on_rounded, color: UserRole.supplier.color),
              title: const Text('Delivery Regions'),
              subtitle: const Text('Addis Ababa, Oromia, Amhara, Sidama'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
            const SizedBox(height: AppDimensions.spacing24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: UserRole.supplier.color,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radius12),
                  ),
                ),
                child: const Text('Save Changes'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditProfile(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Edit profile feature coming soon'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
      ),
    );
  }
}

class _MetricCardData {
  final IconData icon;
  final String value;
  final String label;
  final String subtitle;
  final Color color;
  final String trend;
  final bool trendPositive;

  const _MetricCardData({
    required this.icon,
    required this.value,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.trend,
    required this.trendPositive,
  });
}

class _QuickAction {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
}

class _Recommendation {
  final IconData icon;
  final String title;
  final String subtitle;
  final String actionText;
  final Color color;
  final VoidCallback onTap;

  const _Recommendation({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionText,
    required this.color,
    required this.onTap,
  });
}