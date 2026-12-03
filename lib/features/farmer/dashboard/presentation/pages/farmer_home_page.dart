import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/core/constants/app_dimensions.dart';
import 'package:mobile_app/core/services/agri_images.dart';
import 'package:mobile_app/models/user.dart';
import 'package:mobile_app/models/user_role.dart';
import 'package:mobile_app/core/widgets/agri_image.dart';
import 'package:mobile_app/features/authentication/data/auth_provider.dart';
import 'package:mobile_app/features/marketplace/presentation/providers/product_provider.dart';
import 'package:mobile_app/features/marketplace/presentation/pages/products_page.dart';
import 'package:mobile_app/features/marketplace/presentation/pages/product_details_page.dart';
import 'package:mobile_app/features/marketplace/presentation/widgets/product_card.dart';
import 'package:mobile_app/features/provider/expert/presentation/pages/experts_page.dart';
import 'package:mobile_app/features/provider/expert/presentation/pages/expert_details_page.dart';
import 'package:mobile_app/features/provider/expert/presentation/providers/expert_provider.dart';
import 'package:mobile_app/features/provider/expert/models/expert_specialization.dart';
import 'package:mobile_app/features/shared/help_page.dart';

class FarmerHomePage extends ConsumerWidget {
  const FarmerHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final farmer = user;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(child: _buildHeader(context, user, farmer)),

            // Services Grid
            SliverToBoxAdapter(child: _buildServicesGrid(context)),

            // Marketplace Section
            SliverToBoxAdapter(child: _buildMarketplaceSection(context, ref)),

            // Expert Section
            SliverToBoxAdapter(child: _buildExpertSection(context, ref)),

            const SliverToBoxAdapter(
              child: SizedBox(height: AppDimensions.spacing24),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, User? user, User? farmer) {
    final displayName = user?.fullName ?? farmer?.fullName ?? 'Farmer';
    final location = user?.location ?? farmer?.location ?? 'Ethiopia';
    final backgroundImageUrl = AgriImages.getWelcome(0);
    final compact = MediaQuery.sizeOf(context).width < 400;

    return AgriBackgroundImage(
      imageUrl: backgroundImageUrl,
      colorFilter: null,
      height: 260,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.spacing20,
          AppDimensions.spacing16,
          AppDimensions.spacing20,
          AppDimensions.spacing20,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primaryDark.withValues(alpha: 0.76),
              AppColors.primary.withValues(alpha: 0.62),
              const Color(0xFF102F20).withValues(alpha: 0.84),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(AppDimensions.radius24),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  child: Icon(
                    UserRole.farmer.icon,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: AppDimensions.spacing12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back,',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                      Text(
                        displayName.split(' ').first,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
                if (!compact)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.spacing12,
                      vertical: AppDimensions.spacing6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radius20,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          location.split(',').first,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            SizedBox(
              height: compact
                  ? AppDimensions.spacing12
                  : AppDimensions.spacing20,
            ),
            Container(
              padding: EdgeInsets.all(
                compact ? AppDimensions.spacing12 : AppDimensions.spacing16,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppDimensions.radius16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Icon(Icons.wb_sunny_outlined, color: Colors.white, size: 24),
                  const SizedBox(width: AppDimensions.spacing12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Grow with confidence',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        Text(
                          'Find trusted advice, supplies, and buyers for your harvest.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServicesGrid(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 400;
    final services = [
      _ServiceItem(
        icon: Icons.bug_report_outlined,
        title: 'Crop Issues',
        subtitle: 'Report pests & diseases',
        color: const Color(0xFF23834A),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const ExpertsPage()),
        ),
      ),
      _ServiceItem(
        icon: Icons.support_agent_outlined,
        title: 'Expert Help',
        subtitle: 'Ask agricultural experts',
        color: const Color(0xFF8B65B5),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const ExpertsPage()),
        ),
      ),
      _ServiceItem(
        icon: Icons.storefront_outlined,
        title: 'Agro Inputs',
        subtitle: 'Seeds, fertilizer, tools',
        color: const Color(0xFFE69A24),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const ProductsPage()),
        ),
      ),
      _ServiceItem(
        icon: Icons.menu_book_outlined,
        title: 'Farm Guides',
        subtitle: 'Best practices & tips',
        color: const Color(0xFF2878B5),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const HelpPage()),
          );
        },
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.spacing20,
        AppDimensions.spacing20,
        AppDimensions.spacing20,
        AppDimensions.spacing8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Services',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimensions.spacing16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: compact
                  ? 1
                  : MediaQuery.sizeOf(context).width >= 700
                  ? 4
                  : 2,
              mainAxisSpacing: AppDimensions.spacing12,
              crossAxisSpacing: AppDimensions.spacing12,
              mainAxisExtent: compact ? 88 : 192,
            ),
            itemCount: services.length,
            itemBuilder: (context, index) {
              final service = services[index];
              return _buildServiceCard(context, service, compact: compact);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard(
    BuildContext context,
    _ServiceItem service, {
    required bool compact,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: service.onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radius16),
        child: Container(
          padding: EdgeInsets.all(
            compact ? AppDimensions.spacing12 : AppDimensions.spacing16,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radius16),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: service.color.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: compact
              ? Row(
                  children: [
                    _serviceIcon(service, size: 44),
                    const SizedBox(width: AppDimensions.spacing12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            service.title,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            service.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _serviceIcon(service),
                    const SizedBox(height: AppDimensions.spacing12),
                    Text(
                      service.title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      service.subtitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _serviceIcon(_ServiceItem service, {double size = 52}) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: service.color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(AppDimensions.radius12),
    ),
    child: Icon(service.icon, color: service.color, size: size * .5),
  );

  Widget _buildMarketplaceSection(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(productProvider);
    final products = catalog.products.take(5).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.spacing20,
        AppDimensions.spacing8,
        AppDimensions.spacing20,
        AppDimensions.spacing8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Marketplace',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const ProductsPage()),
                ),
                child: const Text('View all'),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacing12),
          SizedBox(
            height: 186,
            child: catalog.isLoading && products.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : products.isEmpty
                ? const Center(child: Text('No listings available yet.'))
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: products.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) => SizedBox(
                      width: (MediaQuery.sizeOf(context).width - 64).clamp(
                        260.0,
                        340.0,
                      ),
                      child: ProductCard(
                        product: products[index],
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                ProductDetailsPage(product: products[index]),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpertSection(BuildContext context, WidgetRef ref) {
    final expertState = ref.watch(expertsProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.spacing20,
        AppDimensions.spacing16,
        AppDimensions.spacing20,
        AppDimensions.spacing8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Available Experts',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const ExpertsPage()),
                ),
                child: Text(
                  'View all',
                  style: TextStyle(
                    color: UserRole.expert.color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacing12),
          SizedBox(
            height: 172,
            child: expertState.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const Center(
                child: Text('Experts are unavailable right now.'),
              ),
              data: (experts) {
                if (experts.isEmpty) {
                  return const Center(
                    child: Text('No experts are listed yet.'),
                  );
                }
                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: experts.length > 4 ? 4 : experts.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final expert = experts[index];
                    final specialty = expert.specializations.isEmpty
                        ? 'Agricultural advisory'
                        : expert.specializations.first.label;
                    return SizedBox(
                      width: 220,
                      child: Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => ExpertDetailsPage(expert: expert),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor:
                                          UserRole.expert.lightColor,
                                      foregroundColor: UserRole.expert.color,
                                      child: Text(_initials(expert.fullName)),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        expert.fullName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleSmall,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  specialty,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const Spacer(),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.circle,
                                      size: 9,
                                      color: expert.isAvailable
                                          ? AppColors.success
                                          : AppColors.textSecondary,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        expert.isAvailable
                                            ? 'Available'
                                            : 'Unavailable',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    ),
                                    const Icon(
                                      Icons.arrow_forward,
                                      size: 16,
                                      color: AppColors.primary,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'EX';
    return parts.length == 1
        ? parts.first[0].toUpperCase()
        : '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class _ServiceItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ServiceItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
}
