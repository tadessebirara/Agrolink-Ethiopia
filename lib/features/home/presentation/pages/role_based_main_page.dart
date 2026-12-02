import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/core/localization/language_provider.dart';
import 'package:mobile_app/features/authentication/data/auth_provider.dart';
import 'package:mobile_app/features/authentication/presentation/pages/splash_screen.dart';
import 'package:mobile_app/features/buyer/dashboard/presentation/pages/buyer_home_page.dart';
import 'package:mobile_app/features/chat/presentation/pages/messages_page.dart';
import 'package:mobile_app/features/farmer/dashboard/presentation/pages/farmer_home_page.dart';
import 'package:mobile_app/features/marketplace/presentation/pages/products_page.dart';
import 'package:mobile_app/features/marketplace/presentation/pages/marketplace_orders_page.dart';
import 'package:mobile_app/features/agent/farmers/presentation/pages/agent_farmers_page.dart';
import 'package:mobile_app/features/agent/farmers/presentation/pages/assist_listing_page.dart';
import 'package:mobile_app/features/agent/dashboard/presentation/pages/agent_home_page.dart';
import 'package:mobile_app/features/provider/expert/presentation/pages/experts_page.dart';
import 'package:mobile_app/features/provider/expert/presentation/pages/my_consultations_page.dart';
import 'package:mobile_app/features/provider/expert/presentation/pages/my_expert_questions_page.dart';
import 'package:mobile_app/features/provider/dashboard/presentation/pages/provider_home_page.dart';
import 'package:mobile_app/features/shared/help_page.dart';
import 'package:mobile_app/features/shared/notifications_page.dart';
import 'package:mobile_app/features/shared/profile_page.dart';
import 'package:mobile_app/features/shared/settings_page.dart';
import 'package:mobile_app/features/farm_information/presentation/pages/farm_information_page.dart';
import 'package:mobile_app/features/agent/theme/agent_colors.dart';
import 'package:mobile_app/models/user.dart';
import 'package:mobile_app/models/user_role.dart';
import 'package:mobile_app/core/widgets/app_bar.dart';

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
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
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
      backgroundColor: user.role.isAgent
          ? AgentColors.background
          : AppColors.background,
      appBar: FarmerAppBar(
        title: titles[_selectedIndex],
        onAccountAction: _onAccountAction,
        user: user,
      ),
      body: IndexedStack(index: _selectedIndex, children: _cachedPages),
      bottomNavigationBar: NavigationBar(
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
          (context) => const AssistListingPage(),
          (context) => const MessagesPage(),
        ];
      case UserRole.supplier:
        return [
          (context) => const _SupplierDashboardPage(),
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
        return ['Dashboard', 'Farmers', 'Listings', 'Messages'];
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
            label: 'Listings',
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
      MaterialPageRoute(builder: (_) => const FarmInformationPage()),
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
          ],
        );
      },
    );

    if (!mounted || selected == null) return;

    ref.read(appLocaleProvider.notifier).state = Locale(
      selected == 'Amharic' ? 'am' : 'en',
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Language set to $selected (demo)'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _confirmLogout(AuthProvider auth) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Confirm Logout'),
          content: const Text(
            'Are you sure you want to log out of AgroLink Ethiopia?',
          ),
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

// Role-specific destinations in the shared navigation shell.
class _AgentDashboardPage extends StatelessWidget {
  const _AgentDashboardPage();

  @override
  Widget build(BuildContext context) {
    return const AgentHomePage();
  }
}

class _AgentFarmersPage extends StatelessWidget {
  const _AgentFarmersPage();

  @override
  Widget build(BuildContext context) {
    return const AgentFarmersPage();
  }
}

class _SupplierDashboardPage extends StatelessWidget {
  const _SupplierDashboardPage();

  @override
  Widget build(BuildContext context) {
    return const ProviderHomePage();
  }
}

class _SupplierProductsPage extends StatelessWidget {
  const _SupplierProductsPage();

  @override
  Widget build(BuildContext context) {
    return const ProductsPage();
  }
}

class _SupplierOrdersPage extends StatelessWidget {
  const _SupplierOrdersPage();

  @override
  Widget build(BuildContext context) {
    return const MarketplaceOrdersPage(view: OrdersView.seller);
  }
}

class _TraderDashboardPage extends StatelessWidget {
  const _TraderDashboardPage();

  @override
  Widget build(BuildContext context) {
    return const ProviderHomePage();
  }
}

class _TraderMarketplacePage extends StatelessWidget {
  const _TraderMarketplacePage();

  @override
  Widget build(BuildContext context) {
    return const ProductsPage();
  }
}

class _TraderTradesPage extends StatelessWidget {
  const _TraderTradesPage();

  @override
  Widget build(BuildContext context) {
    return const MarketplaceOrdersPage(view: OrdersView.trader);
  }
}

class _ExpertDashboardPage extends StatelessWidget {
  const _ExpertDashboardPage();

  @override
  Widget build(BuildContext context) {
    return const ProviderHomePage();
  }
}

class _ExpertConsultationsPage extends StatelessWidget {
  const _ExpertConsultationsPage();

  @override
  Widget build(BuildContext context) {
    return const MyConsultationsPage();
  }
}

class _ExpertQuestionsPage extends StatelessWidget {
  const _ExpertQuestionsPage();

  @override
  Widget build(BuildContext context) {
    return const MyExpertQuestionsPage();
  }
}

class _BuyerDashboardPage extends StatelessWidget {
  const _BuyerDashboardPage();

  @override
  Widget build(BuildContext context) {
    return const BuyerHomePage();
  }
}

class _BuyerMarketplacePage extends StatelessWidget {
  const _BuyerMarketplacePage();

  @override
  Widget build(BuildContext context) {
    return const ProductsPage();
  }
}

class _BuyerOrdersPage extends StatelessWidget {
  const _BuyerOrdersPage();

  @override
  Widget build(BuildContext context) {
    return const MarketplaceOrdersPage(view: OrdersView.buyer);
  }
}
