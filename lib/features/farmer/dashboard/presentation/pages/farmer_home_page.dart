import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/services/agri_images.dart';
import '../../../../shared/models/user.dart';
import '../../../../shared/models/user_role.dart';
import '../../../../shared/data/demo_users.dart';
import '../../../../shared/widgets/agri_image.dart';
import '../../../../shared/widgets/demo_banner.dart';
import '../../../../features/authentication/data/auth_provider.dart';
import '../../../../features/experts/presentation/pages/ask_expert_page.dart';
import '../../../../features/products/presentation/widgets/product_card.dart';
import '../../../../features/chat/presentation/pages/messages_page.dart';

class FarmerHomePage extends ConsumerWidget {
  const FarmerHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final farmer = DemoUsers.getByRole(UserRole.farmer).firstOrNull;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: _buildHeader(context, user, farmer),
            ),

            // Services Grid
            SliverToBoxAdapter(
              child: _buildServicesGrid(context),
            ),

            // Marketplace Section
            SliverToBoxAdapter(
              child: _buildMarketplaceSection(context, ref),
            ),

            // Expert Section
            SliverToBoxAdapter(
              child: _buildExpertSection(context),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: AppDimensions.spacing24)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, User? user, User? farmer) {
    final displayName = user?.fullName ?? farmer?.fullName ?? 'Farmer';
    final location = user?.location ?? farmer?.location ?? 'Ethiopia';
    final backgroundImageUrl = AgriImages.getWelcome(0);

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
              UserRole.farmer.color.withValues(alpha: 0.9),
              UserRole.farmer.color.withValues(alpha: 0.7),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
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
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacing12,
                    vertical: AppDimensions.spacing6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppDimensions.radius20),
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
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacing20),
          Container(
            padding: const EdgeInsets.all(AppDimensions.spacing16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppDimensions.radius16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.wb_sunny_outlined,
                  color: Colors.white,
                  size: 24,
                ),
                const SizedBox(width: AppDimensions.spacing12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Great weather for farming!',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      Text(
                        'Perfect day to check your crops and connect with buyers.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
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
    final services = [
      _ServiceItem(
        icon: Icons.bug_report_outlined,
        title: 'Crop Issues',
        subtitle: 'Report pests & diseases',
        color: const Color(0xFF23834A),
        onTap: () {
          Navigator.pushNamed(context, '/ask-expert');
        },
      ),
      _ServiceItem(
        icon: Icons.support_agent_outlined,
        title: 'Expert Help',
        subtitle: 'Ask agricultural experts',
        color: const Color(0xFF8B65B5),
        onTap: () {
          Navigator.pushNamed(context, '/ask-expert');
        },
      ),
      _ServiceItem(
        icon: Icons.storefront_outlined,
        title: 'Agro Inputs',
        subtitle: 'Seeds, fertilizer, tools',
        color: const Color(0xFFE69A24),
        onTap: () {
          // Navigate to marketplace tab (index 1)
        },
      ),
      _ServiceItem(
        icon: Icons.menu_book_outlined,
        title: 'Farm Guides',
        subtitle: 'Best practices & tips',
        color: const Color(0xFF2878B5),
        onTap: () {
          Navigator.pushNamed(context, '/help');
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
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: AppDimensions.spacing12,
              crossAxisSpacing: AppDimensions.spacing12,
              childAspectRatio: 1.15,
            ),
            itemCount: services.length,
            itemBuilder: (context, index) {
              final service = services[index];
              return _buildServiceCard(context, service);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard(BuildContext context, _ServiceItem service) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: service.onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radius16),
        child: Container(
          padding: const EdgeInsets.all(AppDimensions.spacing16),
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: service.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppDimensions.radius12),
                ),
                child: Icon(service.icon, color: service.color, size: 26),
              ),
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

  Widget _buildMarketplaceSection(BuildContext context, WidgetRef ref) {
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
                onPressed: () {
                  // Navigate to marketplace tab (index 1)
                  // The parent RoleBasedMainPage handles this
                },
                child: Text(
                  'View all',
                  style: TextStyle(
                    color: UserRole.farmer.color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacing12),
          SizedBox(
            height: 280,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 5,
              padding: const EdgeInsets.only(right: AppDimensions.spacing20),
              itemBuilder: (context, index) {
                return Container(
                  width: 240,
                  margin: EdgeInsets.only(
                    left: index == 0 ? 0 : AppDimensions.spacing12,
                  ),
                  child: _buildProductCard(context, index),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, int index) {
    final products = [
      {'name': 'Organic Teff Grain', 'price': 'ETB 45/kg', 'location': 'Bahir Dar', 'image': '🌾'},
      {'name': 'Premium Coffee Beans', 'price': 'ETB 180/kg', 'location': 'Yirgacheffe', 'image': '☕'},
      {'name': 'Fresh Avocados', 'price': 'ETB 12/piece', 'location': 'Hawassa', 'image': '🥑'},
      {'name': 'Maize (White)', 'price': 'ETB 38/kg', 'location': 'Adama', 'image': '🌽'},
      {'name': 'Sesame Seeds', 'price': 'ETB 95/kg', 'location': 'Humera', 'image': '🌰'},
    ];
    final product = products[index];

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radius16),
        side: BorderSide(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 140,
            width: double.infinity,
            decoration: BoxDecoration(
              color: UserRole.farmer.lightColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppDimensions.radius16),
              ),
            ),
            child: Center(
              child: Text(
                product['image']!,
                style: const TextStyle(fontSize: 48),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppDimensions.spacing12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product['name']!,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 12,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      product['location']!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      product['price']!,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: UserRole.farmer.color,
                          ),
                    ),
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: UserRole.farmer.color,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppDimensions.radius8),
                        ),
                        minimumSize: const Size(0, 32),
                      ),
                      child: const Text(
                        'Sell',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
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

  Widget _buildExpertSection(BuildContext context) {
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Available Experts',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
              ),
              TextButton(
                onPressed: () {
                  // Navigate to experts tab (index 2)
                },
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
            height: 160,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 3,
              padding: const EdgeInsets.only(right: AppDimensions.spacing20),
              itemBuilder: (context, index) {
                return Container(
                  width: 180,
                  margin: EdgeInsets.only(
                    left: index == 0 ? 0 : AppDimensions.spacing12,
                  ),
                  child: _buildExpertCard(context, index),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpertCard(BuildContext context, int index) {
    final experts = [
      {
        'name': 'Dr. Abebe Mekonnen',
        'specialty': 'Crop Production',
        'rating': '4.9',
        'icon': Icons.science_rounded,
        'color': UserRole.expert.color,
      },
      {
        'name': 'Dr. Mekdes Tadesse',
        'specialty': 'Plant Pathology',
        'rating': '4.8',
        'icon': Icons.biotech_rounded,
        'color': UserRole.expert.color,
      },
      {
        'name': 'Dr. Dawit Alemu',
        'specialty': 'Livestock Health',
        'rating': '4.7',
        'icon': Icons.pets_rounded,
        'color': UserRole.expert.color,
      },
    ];
    final expert = experts[index];

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radius16),
        side: BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, '/ask-expert'),
        borderRadius: BorderRadius.circular(AppDimensions.radius16),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spacing16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: (expert['color'] as Color).withValues(alpha: 0.12),
                child: Icon(
                  expert['icon'] as IconData,
                  color: expert['color'] as Color,
                  size: 28,
                ),
              ),
              const SizedBox(height: AppDimensions.spacing10),
              Text(
                expert['name'] as String,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                expert['specialty'] as String,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.star_rounded,
                    color: Colors.amber,
                    size: 14,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    expert['rating'] as String,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: (expert['color'] as Color).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppDimensions.radius20),
                ),
                child: Text(
                  'Consult',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: expert['color'] as Color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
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