
import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../widgets/agent_bottom_navigation.dart';
import '../../agent_dashboard_page.dart';
import '../../../farmers/presentation/pages/agent_farmers_page.dart';

class AgentMainPage extends StatefulWidget {
  const AgentMainPage({super.key});

  @override
  State<AgentMainPage> createState() => _AgentMainPageState();
}

class _AgentMainPageState extends State<AgentMainPage> {
  int _selectedIndex = 0;

  late final List<Widget> _pages = [
    const AgentDashboardPage(),
    const AgentFarmersPage(),
    const _AgentSectionPage(
      title: 'Agricultural Products',
      subtitle:
          'Explore agricultural products and inputs that can support farmers.',
      icon: Icons.inventory_2_outlined,
    ),
    const _AgentSectionPage(
      title: 'Agricultural Suppliers',
      subtitle:
          'Discover agricultural suppliers and help farmers connect with them.',
      icon: Icons.storefront_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: AgentBottomNavigation(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}

class _AgentSectionPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _AgentSectionPage({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 48,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Frontend demo screen',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
