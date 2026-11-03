import 'package:flutter/material.dart';

class FarmerHomePage extends StatefulWidget {
  const FarmerHomePage({super.key});

  @override
  State<FarmerHomePage> createState() => _FarmerHomePageState();
}

class _FarmerHomePageState extends State<FarmerHomePage> {
  int _selectedIndex = 0;

  static const Color primaryGreen = Color(0xFF23834A);
  static const Color darkGreen = Color(0xFF183D29);
  static const Color backgroundColor = Color(0xFFF7F9F6);

  final List<String> _titles = [
    'AgroLink Ethiopia',
    'My Reports',
    'My Profile',
  ];

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      _buildHomePage(),
      _buildReportsPage(),
      _buildProfilePage(),
    ];

    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.eco, color: primaryGreen, size: 29),
            const SizedBox(width: 8),
            Text(
              _titles[_selectedIndex],
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 19,
                color: darkGreen,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () =>
                _showMessage('Notifications will be available soon.'),
            icon: const Icon(Icons.notifications_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: IndexedStack(index: _selectedIndex, children: pages),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'My Reports',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // HOME DASHBOARD

  Widget _buildHomePage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 5),

          const Text(
            'Hello, Farmer! 👋',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Welcome to your agricultural support platform.',
            style: TextStyle(fontSize: 14, color: Colors.black54),
          ),

          const SizedBox(height: 20),

          // FARMER LOCATION
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.location_on_outlined, color: primaryGreen),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Farm Location',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Not registered yet',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: darkGreen,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: Colors.grey),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // REPORT PROBLEM BANNER
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: primaryGreen,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.agriculture, size: 35, color: Colors.white),

                const SizedBox(height: 12),

                const Text(
                  'Need agricultural help?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 7),

                const Text(
                  'Report farming problems and connect '
                  'with agricultural experts.',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),

                const SizedBox(height: 16),

                ElevatedButton.icon(
                  onPressed: () {
                    _showMessage(
                      'Agricultural reporting will be implemented next.',
                    );
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Report a Problem'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: primaryGreen,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          // SERVICES
          const Text(
            'Agricultural Services',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: _serviceCard(
                  icon: Icons.bug_report_outlined,
                  title: 'Crop Problems',
                  subtitle: 'Report pests and diseases',
                  onTap: () =>
                      _showMessage('Crop problem reporting is coming next.'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _serviceCard(
                  icon: Icons.support_agent,
                  title: 'Expert Support',
                  subtitle: 'Get farming guidance',
                  onTap: () =>
                      _showMessage('Expert consultation is coming soon.'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _serviceCard(
                  icon: Icons.storefront_outlined,
                  title: 'Agro Suppliers',
                  subtitle: 'Find agricultural inputs',
                  onTap: () =>
                      _showMessage('Supplier services are coming soon.'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _serviceCard(
                  icon: Icons.menu_book_outlined,
                  title: 'Farm Guidance',
                  subtitle: 'Learn farming practices',
                  onTap: () => _showMessage('Farm guidance is coming soon.'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          // RECENT REPORTS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Reports',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: darkGreen,
                ),
              ),

              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedIndex = 1;
                  });
                },
                child: const Text('View all'),
              ),
            ],
          ),

          const SizedBox(height: 8),

          _reportCard(
            title: 'No reports submitted yet',
            description:
                'Your submitted agricultural problems will appear here.',
            status: 'Empty',
            icon: Icons.assignment_outlined,
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // REUSABLE SERVICE CARD

  Widget _serviceCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 30, color: primaryGreen),

            const SizedBox(height: 13),

            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: darkGreen,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              subtitle,
              style: const TextStyle(fontSize: 11, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  // REPORT CARD

  Widget _reportCard({
    required String title,
    required String description,
    required String status,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: primaryGreen, size: 30),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // MY REPORTS SCREEN

  Widget _buildReportsPage() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_outlined, size: 65, color: primaryGreen),
            SizedBox(height: 15),
            Text(
              'My Agricultural Reports',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: darkGreen,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'You have not submitted any reports yet. '
              'Your report history will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  // FARMER PROFILE SCREEN

  Widget _buildProfilePage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 25),

        const CircleAvatar(
          radius: 45,
          backgroundColor: Color(0xFFE2F1E5),
          child: Icon(Icons.person, size: 50, color: primaryGreen),
        ),

        const SizedBox(height: 15),

        const Center(
          child: Text(
            'Farmer Profile',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
        ),

        const SizedBox(height: 5),

        const Center(
          child: Text(
            'Complete your profile to get started.',
            style: TextStyle(color: Colors.black54),
          ),
        ),

        const SizedBox(height: 30),

        _profileOption(Icons.person_outline, 'Personal Information'),

        _profileOption(Icons.agriculture_outlined, 'Farm Information'),

        _profileOption(Icons.language, 'Language'),

        _profileOption(Icons.settings_outlined, 'Settings'),
      ],
    );
  }

  Widget _profileOption(IconData icon, String title) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: primaryGreen),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          _showMessage('$title will be implemented soon.');
        },
      ),
    );
  }
}
