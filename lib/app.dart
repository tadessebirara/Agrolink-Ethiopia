import 'package:flutter/material.dart';

import 'core/constants/app_colors.dart';
import 'core/constants/app_strings.dart';
import 'core/localization/language_config.dart';
import 'core/theme/app_theme.dart';

import 'shared/pages/demo_feature_page.dart';
import 'shared/widgets/farmer_app_bar.dart';
import 'shared/widgets/farmer_bottom_navigation.dart';

import 'features/authentication/presentation/pages/splash_screen.dart';
import 'features/products/presentation/pages/products_page.dart';
import 'features/suppliers/presentation/pages/suppliers_page.dart';
import 'features/experts/presentation/pages/experts_page.dart';

class AgroLinkApp extends StatelessWidget {
  const AgroLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
      routes: {'/home': (context) => const FarmerMainPage()},
    );
  }
}

// --------------------------------------------------
// FARMER MAIN PAGE
// --------------------------------------------------

class FarmerMainPage extends StatefulWidget {
  const FarmerMainPage({super.key});

  @override
  State<FarmerMainPage> createState() => _FarmerMainPageState();
}

class _FarmerMainPageState extends State<FarmerMainPage> {
  int _selectedIndex = 0;

  static const List<String> _titles = [
    AppStrings.appName,
    AppStrings.products,
    AppStrings.experts,
    AppStrings.suppliers,
  ];

  // --------------------------------------------------
  // FEEDBACK MESSAGE
  // --------------------------------------------------

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  // --------------------------------------------------
  // LOGOUT CONFIRMATION
  // --------------------------------------------------

  Future<void> _confirmLogout() async {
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
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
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

    // Clear the dashboard and all previous navigation history.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const SplashScreen()),
      (route) => false,
    );
  }

  // --------------------------------------------------
  // ACCOUNT MENU ACTIONS
  // --------------------------------------------------

  void _onAccountAction(String action) {
    switch (action) {
      case 'profile':
        _openDemoPage(
          'My Profile',
          Icons.person_outline,
          'View and edit your personal farmer profile information.',
        );
        break;

      case 'farm':
        _openDemoPage(
          'Farm Information',
          Icons.agriculture_outlined,
          'Manage your farm details, crops, and production information.',
        );
        break;

      case 'notifications':
        _openDemoPage(
          'Notifications',
          Icons.notifications_outlined,
          'Review alerts, expert replies, and platform updates.',
        );
        break;

      case 'language':
        _showLanguageDialog();
        break;

      case 'settings':
        _openDemoPage(
          'Settings',
          Icons.settings_outlined,
          'Adjust app preferences and account settings.',
        );
        break;

      case 'help':
        _openDemoPage(
          'Help and Support',
          Icons.help_outline,
          'Find guidance on using AgroLink Ethiopia.',
        );
        break;

      case 'logout':
        _confirmLogout();
        break;

      default:
        _showMessage('This feature is not available yet.');
    }
  }

  void _openDemoPage(String title, IconData icon, String description) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DemoFeaturePage(
          title: title,
          icon: icon,
          description: description,
        ),
      ),
    );
  }

  Future<void> _showLanguageDialog() async {
    final selected = await showDialog<AppLanguage?>(
      context: context,
      builder: (dialogContext) {
        return SimpleDialog(
          title: const Text('Language'),
          children: [
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, AppLanguage.english),
              child: const Text('English'),
            ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, AppLanguage.amharic),
              child: const Text('አማርኛ'),
            ),
          ],
        );
      },
    );

    if (!mounted || selected == null) return;

    _showMessage('Language set to ${selected.name} (demo).');
  }

  // --------------------------------------------------
  // BOTTOM NAVIGATION
  // --------------------------------------------------

  void _navigateTo(int index) {
    if (index < 0 || index >= _titles.length) return;

    setState(() {
      _selectedIndex = index;
    });
  }

  // --------------------------------------------------
  // MAIN APPLICATION LAYOUT
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      FarmerHomePage(onNavigate: _navigateTo),
      const ProductsPage(),
      const ExpertsPage(),
      const SuppliersPage(),
    ];

    return Scaffold(
      appBar: FarmerAppBar(
        title: _titles[_selectedIndex],
        onAccountAction: _onAccountAction,
      ),
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: FarmerBottomNavigation(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _navigateTo,
      ),
    );
  }
}

// --------------------------------------------------
// FARMER HOME DASHBOARD
// --------------------------------------------------

class FarmerHomePage extends StatelessWidget {
  final ValueChanged<int> onNavigate;

  const FarmerHomePage({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.welcomeTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),

          const SizedBox(height: 6),

          Text(
            AppStrings.welcomeDescription,
            style: Theme.of(context).textTheme.bodyMedium,
          ),

          const SizedBox(height: 24),

          // PROMOTIONAL SECTION
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.agriculture_outlined, color: Colors.white, size: 36),
                SizedBox(height: 14),
                Text(
                  'Grow your agricultural business',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Discover opportunities and connect with the '
                  'agricultural community.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          Text(
            'What would you like to do?',
            style: Theme.of(context).textTheme.titleLarge,
          ),

          const SizedBox(height: 16),

          _HomeServiceCard(
            icon: Icons.inventory_2_outlined,
            title: AppStrings.showcaseProducts,
            description: 'Publish your farm products for buyers.',
            onTap: () => onNavigate(1),
          ),

          const SizedBox(height: 12),

          _HomeServiceCard(
            icon: Icons.support_agent_outlined,
            title: AppStrings.getExpertSupport,
            description: 'Ask questions and get agricultural advice.',
            onTap: () => onNavigate(2),
          ),

          const SizedBox(height: 12),

          _HomeServiceCard(
            icon: Icons.store_outlined,
            title: AppStrings.findSuppliers,
            description: 'Discover seeds, fertilizers, and other inputs.',
            onTap: () => onNavigate(3),
          ),

          const SizedBox(height: 12),

          _HomeServiceCard(
            icon: Icons.menu_book_outlined,
            title: AppStrings.farmInformation,
            description: 'Explore useful agricultural information.',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const DemoFeaturePage(
                  title: 'Farm Information',
                  icon: Icons.menu_book_outlined,
                  description:
                      'Explore useful agricultural information and farm guides.',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// REUSABLE HOME SERVICE CARD
// --------------------------------------------------

class _HomeServiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback? onTap;

  const _HomeServiceCard({
    required this.icon,
    required this.title,
    required this.description,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.primary, size: 25),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
