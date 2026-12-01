import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../shared/models/user_role.dart';
import '../../../../shared/models/user.dart';
import '../../../../shared/widgets/farmer_app_bar.dart';
import '../../../../shared/widgets/farmer_bottom_navigation.dart';
import '../../../../shared/pages/profile_page.dart';
import '../../../../shared/pages/settings_page.dart';
import '../../../../shared/pages/notifications_page.dart';
import '../../../../shared/pages/help_page.dart';
import '../../../../features/authentication/data/auth_provider.dart';
import '../../../../features/authentication/presentation/pages/splash_screen.dart';
import '../../../../features/home/presentation/pages/farmer_home_page.dart';
import '../../../../features/products/presentation/pages/products_page.dart'
    show ProductsPage;
import '../../../../features/experts/presentation/pages/experts_page.dart'
    show ExpertsPage;
import '../../../../features/suppliers/presentation/pages/suppliers_page.dart'
    show SuppliersPage;
import '../../../../features/suppliers/presentation/pages/supplier_dashboard_page.dart'
    show SupplierDashboardPage;
import '../../../../features/chat/presentation/pages/messages_page.dart';

class RoleBasedMainPage extends ConsumerStatefulWidget {
  const RoleBasedMainPage({super.key});

  @override
  ConsumerState<RoleBasedMainPage> createState() => _RoleBasedMainPageState();
}

class _RoleBasedMainPageState extends ConsumerState<RoleBasedMainPage> {
  int _selectedIndex = 0;
  UserRole? _lastRole;
  final List<Widget> _cachedPages = [];

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Reset selected index when role changes
    if (_lastRole != user.role) {
      _selectedIndex = 0;
      _lastRole = user.role;
      _cachedPages.clear();
    }

    final titles = _getTitlesForRole(user.role);
    final bottomNavItems = _getBottomNavItemsForRole(user.role);

    // Ensure cached pages exist for current role
    while (_cachedPages.length < _getPageBuildersForRole(user.role).length) {
      final builder = _getPageBuildersForRole(user.role)[_cachedPages.length];
      _cachedPages.add(builder(context));
    }

    if (_selectedIndex >= _cachedPages.length) {
      _selectedIndex = 0;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: FarmerAppBar(
        title: titles[_selectedIndex],
        onAccountAction: _onAccountAction,
        user: user,
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _cachedPages,
      ),
      bottomNavigationBar: FarmerBottomNavigation(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: bottomNavItems,
      ),
    );
  }

  List<Widget Function(BuildContext)> _getPageBuildersForRole(UserRole role) {
    switch (role) {
      case UserRole.farmer:
        return [
          (context) => const FarmerHomePage(),
          (context) => const ProductsPage(),
          (context) => const ExpertsPage(),
          (context) => const MessagesPage(),
        ];
      case UserRole.agent:
        return [
          (context) => const _AgentDashboardPage(),
          (context) => const _AgentFarmersPage(),
          (context) => const _AgentReportsPage(),
          (context) => const MessagesPage(),
        ];
      case UserRole.supplier:
        return [
          (context) => const SupplierDashboardPage(),
          (context) => const ProductsPage(),
          (context) => const _SupplierOrdersPage(),
          (context) => const MessagesPage(),
        ];
      case UserRole.trader:
        return [
          (context) => const _TraderDashboardPage(),
          (context) => const _TraderMarketplacePage(),
          (context) => const _TraderTradesPage(),
          (context) => const MessagesPage(),
        ];
      case UserRole.expert:
        return [
          (context) => const _ExpertDashboardPage(),
          (context) => const _ExpertConsultationsPage(),
          (context) => const _ExpertQuestionsPage(),
          (context) => const MessagesPage(),
        ];
      case UserRole.buyer:
        return [
          (context) => const _BuyerDashboardPage(),
          (context) => const _BuyerMarketplacePage(),
          (context) => const _BuyerOrdersPage(),
          (context) => const MessagesPage(),
        ];
    }
  }

  List<String> _getTitlesForRole(UserRole role) {
    switch (role) {
      case UserRole.farmer:
        return ['Home', 'Market', 'Experts', 'Messages'];
      case UserRole.agent:
        return ['Dashboard', 'Farmers', 'Reports', 'Messages'];
      case UserRole.supplier:
        return ['Dashboard', 'Products', 'Orders', 'Messages'];
      case UserRole.trader:
        return ['Dashboard', 'Marketplace', 'My Trades', 'Messages'];
      case UserRole.expert:
        return ['Dashboard', 'Consultations', 'Questions', 'Messages'];
      case UserRole.buyer:
        return ['Dashboard', 'Marketplace', 'My Orders', 'Messages'];
    }
  }

  List<NavigationDestination> _getBottomNavItemsForRole(UserRole role) {
    switch (role) {
      case UserRole.farmer:
        return [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Market',
          ),
          const NavigationDestination(
            icon: Icon(Icons.support_agent_outlined),
            selectedIcon: Icon(Icons.support_agent),
            label: 'Experts',
          ),
          const NavigationDestination(
            icon: Icon(Icons.chat_outlined),
            selectedIcon: Icon(Icons.chat),
            label: 'Messages',
          ),
        ];
      case UserRole.agent:
        return [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          const NavigationDestination(
            icon: Icon(Icons.people_outlined),
            selectedIcon: Icon(Icons.people),
            label: 'Farmers',
          ),
          const NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Reports',
          ),
          const NavigationDestination(
            icon: Icon(Icons.chat_outlined),
            selectedIcon: Icon(Icons.chat),
            label: 'Messages',
          ),
        ];
      case UserRole.supplier:
        return [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          const NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Products',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
          const NavigationDestination(
            icon: Icon(Icons.chat_outlined),
            selectedIcon: Icon(Icons.chat),
            label: 'Messages',
          ),
        ];
      case UserRole.trader:
        return [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Marketplace',
          ),
          const NavigationDestination(
            icon: Icon(Icons.swap_horiz_outlined),
            selectedIcon: Icon(Icons.swap_horiz),
            label: 'Trades',
          ),
          const NavigationDestination(
            icon: Icon(Icons.chat_outlined),
            selectedIcon: Icon(Icons.chat),
            label: 'Messages',
          ),
        ];
      case UserRole.expert:
        return [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          const NavigationDestination(
            icon: Icon(Icons.video_call_outlined),
            selectedIcon: Icon(Icons.video_call),
            label: 'Consultations',
          ),
          const NavigationDestination(
            icon: Icon(Icons.help_outlined),
            selectedIcon: Icon(Icons.help),
            label: 'Questions',
          ),
          const NavigationDestination(
            icon: Icon(Icons.chat_outlined),
            selectedIcon: Icon(Icons.chat),
            label: 'Messages',
          ),
        ];
      case UserRole.buyer:
        return [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          const NavigationDestination(
            icon: Icon(Icons.shopping_basket_outlined),
            selectedIcon: Icon(Icons.shopping_basket),
            label: 'Marketplace',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_outlined),
            selectedIcon: Icon(Icons.receipt),
            label: 'Orders',
          ),
          const NavigationDestination(
            icon: Icon(Icons.chat_outlined),
            selectedIcon: Icon(Icons.chat),
            label: 'Messages',
          ),
        ];
    }
  }

  Future<void> _onAccountAction(String action) async {
    final auth = ref.read(authProvider.notifier);
    final user = ref.read(authProvider).currentUser;

    switch (action) {
      case 'profile':
        _openProfilePage(user!);
        break;
      case 'farm':
        _openFarmPage();
        break;
      case 'farmers':
        _openFarmersPage();
        break;
      case 'inventory':
        _openInventoryPage();
        break;
      case 'trades':
        _openTradesPage();
        break;
      case 'consultations':
        _openConsultationsPage();
        break;
      case 'orders':
        _openOrdersPage();
        break;
      case 'settings':
        _openSettingsPage();
        break;
      case 'notifications':
        _openNotificationsPage();
        break;
      case 'language':
        _showLanguageDialog();
        break;
      case 'help':
        _openHelpPage();
        break;
      case 'logout':
        await _confirmLogout(auth);
        break;
    }
  }

  void _openProfilePage(User user) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProfilePage(user: user)),
    );
  }

  void _openFarmPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const _FarmInfoPage()),
    );
  }

  void _openFarmersPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const _AgentFarmersPage()),
    );
  }

  void _openInventoryPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const _SupplierProductsPage()),
    );
  }

  void _openTradesPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const _TraderTradesPage()),
    );
  }

  void _openConsultationsPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const _ExpertConsultationsPage()),
    );
  }

  void _openOrdersPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const _BuyerOrdersPage()),
    );
  }

  void _openSettingsPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsPage()),
    );
  }

  void _openNotificationsPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NotificationsPage()),
    );
  }

  void _openHelpPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HelpPage()),
    );
  }

  Future<void> _showLanguageDialog() async {
    final selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return SimpleDialog(
          title: const Text('Language'),
          children: [
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, 'English'),
              child: const Text('English'),
            ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, 'Amharic'),
              child: const Text('አማርኛ'),
            ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, 'Afaan Oromoo'),
              child: const Text('Afaan Oromoo'),
            ),
          ],
        );
      },
    );

    if (!mounted || selected == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Language set to $selected (demo)'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _confirmLogout(AuthNotifier auth) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Confirm Logout'),
          content: const Text('Are you sure you want to log out of AgroLink Ethiopia?'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (!mounted || shouldLogout != true) return;

    auth.logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const SplashScreen()),
        (route) => false,
      );
    }
  }
}

// Placeholder pages for role-specific features
class _AgentDashboardPage extends StatelessWidget {
  const _AgentDashboardPage();

  @override
  Widget build(BuildContext context) {
    return _buildRolePlaceholder(context, 'Agent Dashboard', Icons.dashboard_rounded,
        'Manage your assigned farmers and field activities', UserRole.agent);
  }
}

class _AgentFarmersPage extends StatelessWidget {
  const _AgentFarmersPage();

  @override
  Widget build(BuildContext context) {
    return _buildRolePlaceholder(context, 'My Farmers', Icons.people_rounded,
        'View and manage farmers under your supervision', UserRole.agent);
  }
}

class _AgentReportsPage extends StatelessWidget {
  const _AgentReportsPage();

  @override
  Widget build(BuildContext context) {
    return _buildRolePlaceholder(context, 'Field Reports', Icons.assignment_rounded,
        'Create and view field visit reports', UserRole.agent);
  }
}

class _SupplierDashboardPage extends StatelessWidget {
  const _SupplierDashboardPage();

  @override
  Widget build(BuildContext context) {
    return _buildRolePlaceholder(context, 'Supplier Dashboard', Icons.dashboard_rounded,
        'Monitor your business performance and inventory', UserRole.supplier);
  }
}

class _SupplierProductsPage extends StatelessWidget {
  const _SupplierProductsPage();

  @override
  Widget build(BuildContext context) {
    return _buildRolePlaceholder(context, 'My Products', Icons.inventory_2_rounded,
        'Manage your product listings and inventory', UserRole.supplier);
  }
}

class _SupplierOrdersPage extends StatelessWidget {
  const _SupplierOrdersPage();

  @override
  Widget build(BuildContext context) {
    return _buildRolePlaceholder(context, 'Orders', Icons.receipt_long_rounded,
        'View and fulfill customer orders', UserRole.supplier);
  }
}

class _TraderDashboardPage extends StatelessWidget {
  const _TraderDashboardPage();

  @override
  Widget build(BuildContext context) {
    return _buildRolePlaceholder(context, 'Trader Dashboard', Icons.dashboard_rounded,
        'Track your trading activities and market opportunities', UserRole.trader);
  }
}

class _TraderMarketplacePage extends StatelessWidget {
  const _TraderMarketplacePage();

  @override
  Widget build(BuildContext context) {
    return _buildRolePlaceholder(context, 'Marketplace', Icons.storefront_rounded,
        'Browse products and connect with farmers', UserRole.trader);
  }
}

class _TraderTradesPage extends StatelessWidget {
  const _TraderTradesPage();

  @override
  Widget build(BuildContext context) {
    return _buildRolePlaceholder(context, 'My Trades', Icons.swap_horiz_rounded,
        'Manage your active and completed trades', UserRole.trader);
  }
}

class _ExpertDashboardPage extends StatelessWidget {
  const _ExpertDashboardPage();

  @override
  Widget build(BuildContext context) {
    return _buildRolePlaceholder(context, 'Expert Dashboard', Icons.dashboard_rounded,
        'Manage your consultations and farmer questions', UserRole.expert);
  }
}

class _ExpertConsultationsPage extends StatelessWidget {
  const _ExpertConsultationsPage();

  @override
  Widget build(BuildContext context) {
    return _buildRolePlaceholder(context, 'Consultations', Icons.video_call_rounded,
        'Schedule and conduct video consultations', UserRole.expert);
  }
}

class _ExpertQuestionsPage extends StatelessWidget {
  const _ExpertQuestionsPage();

  @override
  Widget build(BuildContext context) {
    return _buildRolePlaceholder(context, 'Questions', Icons.help_rounded,
        'Answer farmer questions and provide advice', UserRole.expert);
  }
}

class _BuyerDashboardPage extends StatelessWidget {
  const _BuyerDashboardPage();

  @override
  Widget build(BuildContext context) {
    return _buildRolePlaceholder(context, 'Buyer Dashboard', Icons.dashboard_rounded,
        'Track your procurement and supplier relationships', UserRole.buyer);
  }
}

class _BuyerMarketplacePage extends StatelessWidget {
  const _BuyerMarketplacePage();

  @override
  Widget build(BuildContext context) {
    return _buildRolePlaceholder(context, 'Marketplace', Icons.shopping_basket_rounded,
        'Browse and source products from farmers and traders', UserRole.buyer);
  }
}

class _BuyerOrdersPage extends StatelessWidget {
  const _BuyerOrdersPage();

  @override
  Widget build(BuildContext context) {
    return _buildRolePlaceholder(context, 'My Orders', Icons.receipt_rounded,
        'Track your orders and deliveries', UserRole.buyer);
  }
}

class _FarmInfoPage extends StatelessWidget {
  const _FarmInfoPage();

  @override
  Widget build(BuildContext context) {
    return _buildRolePlaceholder(context, 'Farm Information', Icons.agriculture_rounded,
        'Manage your farm details, crops, and production information', UserRole.farmer);
  }
}

Widget _buildRolePlaceholder(
  BuildContext context,
  String title,
  IconData icon,
  String description,
  UserRole role,
) {
  final color = role.color;
  final lightColor = role.lightColor;

  return Scaffold(
    backgroundColor: AppColors.background,
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.spacing20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppDimensions.spacing20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color.withValues(alpha: 0.1), color.withValues(alpha: 0.02)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppDimensions.radius16),
                border: Border.all(color: color.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: lightColor,
                      borderRadius: BorderRadius.circular(AppDimensions.radius12),
                    ),
                    child: Icon(icon, color: color, size: 28),
                  ),
                  const SizedBox(height: AppDimensions.spacing12),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacing8),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.spacing24),
            Text(
              'Features',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppDimensions.spacing16),
            _buildFeatureGrid(context, role),
          ],
        ),
      ),
    ),
  );
}

Widget _buildFeatureGrid(BuildContext context, UserRole role) {
  final features = _getFeaturesForRole(role);
  final color = role.color;

  return GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      mainAxisSpacing: AppDimensions.spacing12,
      crossAxisSpacing: AppDimensions.spacing12,
      childAspectRatio: 1.3,
    ),
    itemCount: features.length,
    itemBuilder: (context, index) {
      final feature = features[index];
      return Container(
        padding: const EdgeInsets.all(AppDimensions.spacing16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radius16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppDimensions.radius12),
              ),
              child: Icon(feature.icon, color: color, size: 24),
            ),
            const SizedBox(height: AppDimensions.spacing10),
            Text(
              feature.title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppDimensions.spacing4),
            Text(
              feature.subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _FeatureItem {
  final IconData icon;
  final String title;
  final String subtitle;

  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
}

List<_FeatureItem> _getFeaturesForRole(UserRole role) {
  switch (role) {
    case UserRole.agent:
      return [
        const _FeatureItem(icon: Icons.person_add_rounded, title: 'Register Farmers', subtitle: 'Add new farmers to system'),
        const _FeatureItem(icon: Icons.location_on_rounded, title: 'Field Visits', subtitle: 'Schedule and log visits'),
        const _FeatureItem(icon: Icons.assignment_rounded, title: 'Submit Reports', subtitle: 'File field reports'),
        const _FeatureItem(icon: Icons.chat_rounded, title: 'Farmer Chat', subtitle: 'Communicate with farmers'),
        const _FeatureItem(icon: Icons.analytics_rounded, title: 'Analytics', subtitle: 'View performance metrics'),
        const _FeatureItem(icon: Icons.calendar_today_rounded, title: 'Schedule', subtitle: 'Manage appointments'),
      ];
    case UserRole.supplier:
      return [
        const _FeatureItem(icon: Icons.add_box_rounded, title: 'Add Products', subtitle: 'List new inventory items'),
        const _FeatureItem(icon: Icons.inventory_rounded, title: 'Stock Management', subtitle: 'Track inventory levels'),
        const _FeatureItem(icon: Icons.receipt_rounded, title: 'Order Processing', subtitle: 'Fulfill customer orders'),
        const _FeatureItem(icon: Icons.local_shipping_rounded, title: 'Delivery Tracking', subtitle: 'Manage shipments'),
        const _FeatureItem(icon: Icons.attach_money_rounded, title: 'Pricing', subtitle: 'Set and update prices'),
        const _FeatureItem(icon: Icons.chat_rounded, title: 'Customer Chat', subtitle: 'Communicate with buyers'),
      ];
    case UserRole.trader:
      return [
        const _FeatureItem(icon: Icons.search_rounded, title: 'Browse Products', subtitle: 'Find products to trade'),
        const _FeatureItem(icon: Icons.add_shopping_cart_rounded, title: 'Create Buy Orders', subtitle: 'Place purchase orders'),
        const _FeatureItem(icon: Icons.swap_horiz_rounded, title: 'Manage Trades', subtitle: 'Track active trades'),
        const _FeatureItem(icon: Icons.trending_up_rounded, title: 'Market Prices', subtitle: 'View price trends'),
        const _FeatureItem(icon: Icons.analytics_rounded, title: 'Trade Analytics', subtitle: 'Performance insights'),
        const _FeatureItem(icon: Icons.chat_rounded, title: 'Negotiate', subtitle: 'Chat with counterparties'),
      ];
    case UserRole.expert:
      return [
        const _FeatureItem(icon: Icons.question_answer_rounded, title: 'Answer Questions', subtitle: 'Help farmers with queries'),
        const _FeatureItem(icon: Icons.video_call_rounded, title: 'Video Consultations', subtitle: 'Schedule live sessions'),
        const _FeatureItem(icon: Icons.article_rounded, title: 'Publish Articles', subtitle: 'Share knowledge'),
        const _FeatureItem(icon: Icons.calendar_today_rounded, title: 'Schedule', subtitle: 'Manage appointments'),
        const _FeatureItem(icon: Icons.star_rounded, title: 'Ratings & Reviews', subtitle: 'View farmer feedback'),
        const _FeatureItem(icon: Icons.chat_rounded, title: 'Direct Chat', subtitle: 'Message farmers directly'),
      ];
    case UserRole.buyer:
      return [
        const _FeatureItem(icon: Icons.shopping_basket_rounded, title: 'Browse Products', subtitle: 'Source from farmers'),
        const _FeatureItem(icon: Icons.add_shopping_cart_rounded, title: 'Place Orders', subtitle: 'Purchase products'),
        const _FeatureItem(icon: Icons.track_changes_rounded, title: 'Track Deliveries', subtitle: 'Monitor shipments'),
        const _FeatureItem(icon: Icons.favorite_rounded, title: 'Saved Suppliers', subtitle: 'Favorite sellers'),
        const _FeatureItem(icon: Icons.analytics_rounded, title: 'Procurement Analytics', subtitle: 'Spending insights'),
        const _FeatureItem(icon: Icons.chat_rounded, title: 'Supplier Chat', subtitle: 'Negotiate with sellers'),
      ];
    default:
      return [];
  }
}