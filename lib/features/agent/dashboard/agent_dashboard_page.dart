
import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../splash/presentation/pages/agent_splash_screen.dart';

class AgentDashboardPage extends StatelessWidget {
  const AgentDashboardPage({super.key});

  static final GlobalKey _profileIconKey = GlobalKey();

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Profile popup positioned relative to the top-right user icon.
  Future<void> _openAgentProfile(BuildContext context) async {
    final RenderBox? button = _profileIconKey.currentContext
        ?.findRenderObject() as RenderBox?;

    if (button == null) return;

    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;

    final Offset position = button.localToGlobal(
      Offset.zero,
      ancestor: overlay,
    );

    final double right = overlay.size.width -
        position.dx -
        button.size.width;

    final result = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx - 285 + button.size.width,
        position.dy + button.size.height + 8,
        right,
        0,
      ),
      constraints: const BoxConstraints(
        minWidth: 300,
        maxWidth: 340,
        maxHeight: 570,
      ),
      color: Colors.white,
      elevation: 12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      items: [
        PopupMenuItem<String>(
          enabled: false,
          padding: EdgeInsets.zero,
          child: AgentProfilePopup(
            onLogout: () {
              Navigator.pop(context, 'logout');
            },
            onAction: (message) {
              Navigator.pop(context);
              _showMessage(context, message);
            },
          ),
        ),
      ],
    );

    if (result == 'logout' && context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const AgentSplashScreen(),
        ),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _header(context),
                  const SizedBox(height: 22),
                  _heroBanner(context),
                  const SizedBox(height: 26),
                  _sectionHeader(context, 'Your Impact at a Glance'),
                  const SizedBox(height: 14),
                  _impactGrid(),
                  const SizedBox(height: 26),
                  const Text(
                    'Support Farmers',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Choose an activity to get started',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _quickActions(context),
                  const SizedBox(height: 28),
                  _sectionHeader(context, 'Your Daily Priorities'),
                  const SizedBox(height: 14),
                  _priorityCard(context),
                  const SizedBox(height: 20),
                  _missionCard(),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AgroLink',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                'Agent',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 7,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF5E4),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFFDCA3)),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: AppColors.warning,
                  size: 20,
                ),
                SizedBox(width: 7),
                Expanded(
                  child: Text(
                    'Preview data: dashboard figures are examples. '
                    'Live information will come from AgroLink.',
                    style: TextStyle(
                      fontSize: 10,
                      height: 1.35,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        InkWell(
          key: _profileIconKey,
          onTap: () => _openAgentProfile(context),
          borderRadius: BorderRadius.circular(30),
          child: const CircleAvatar(
            radius: 25,
            backgroundColor: AppColors.primaryLight,
            child: Icon(
              Icons.person,
              size: 30,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _heroBanner(BuildContext context) {
    return Container(
      height: 185,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [
            Color(0xFFD9EEDB),
            Color(0xFFEAF5E7),
            Color(0xFFC8E5C7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          const Expanded(
            flex: 4,
            child: Icon(
              Icons.agriculture_rounded,
              size: 90,
              color: AppColors.primary,
            ),
          ),
          Expanded(
            flex: 6,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Together for\nThriving Agriculture',
                  style: TextStyle(
                    fontSize: 21,
                    height: 1.15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 9),
                const Text(
                  'Support farmers. Grow Ethiopia.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 13),
                InkWell(
                  onTap: () => _showMessage(
                    context,
                    'Your mission information is a demo.',
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Text(
                      'Your Mission  →',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String title) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        TextButton(
          onPressed: () => _showMessage(
            context,
            '$title details are demo content.',
          ),
          child: const Text(
            'View Details  →',
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _impactGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.85,
      children: const [
        _ImpactCard(
          icon: Icons.people_alt_rounded,
          value: '28',
          label: 'Farmers Assisted',
          color: Color(0xFF1976D2),
          background: Color(0xFFE4F0FF),
        ),
        _ImpactCard(
          icon: Icons.warning_rounded,
          value: '5',
          label: 'Open Issues',
          color: Color(0xFFE99A16),
          background: Color(0xFFFFF2DD),
        ),
        _ImpactCard(
          icon: Icons.check_circle_rounded,
          value: '23',
          label: 'Issues Resolved',
          color: Color(0xFF299447),
          background: Color(0xFFE7F5E5),
        ),
        _ImpactCard(
          icon: Icons.calendar_month_rounded,
          value: '3',
          label: 'Follow-ups Due',
          color: Color(0xFF873BD0),
          background: Color(0xFFF1E5FC),
        ),
      ],
    );
  }

  Widget _quickActions(BuildContext context) {
    return Row(
      children: [
        _actionCard(
          context,
          Icons.person_add_alt_1,
          'Register\nFarmer',
          const Color(0xFFE4F0FF),
          Colors.blue,
        ),
        _actionCard(
          context,
          Icons.warning_amber_rounded,
          'Report\nIssue',
          const Color(0xFFFFF0DF),
          Colors.orange,
        ),
        _actionCard(
          context,
          Icons.groups_rounded,
          'My Farmers',
          const Color(0xFFE8F5E5),
          AppColors.primary,
        ),
        _actionCard(
          context,
          Icons.headset_mic_rounded,
          'Follow-ups',
          const Color(0xFFF1E5FC),
          Colors.deepPurple,
        ),
      ],
    );
  }

  Widget _actionCard(
    BuildContext context,
    IconData icon,
    String label,
    Color background,
    Color foreground,
  ) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(right: 6),
        child: InkWell(
          onTap: () => _showMessage(
            context,
            '$label is a frontend demo action.',
          ),
          borderRadius: BorderRadius.circular(15),
          child: Container(
            height: 112,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: foreground, size: 29),
                const SizedBox(height: 10),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _priorityCard(BuildContext context) {
    return InkWell(
      onTap: () => _showMessage(
        context,
        'Pending issues list is demo content.',
      ),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF5E5),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFFFE1AD)),
        ),
        child: const Row(
          children: [
            CircleAvatar(
              backgroundColor: Color(0xFFFFA000),
              child: Icon(
                Icons.priority_high_rounded,
                color: Colors.white,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pending Issues',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Review and follow up on reported agricultural problems.',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            CircleAvatar(
              radius: 15,
              backgroundColor: Color(0xFFFFA000),
              child: Text(
                '5',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(width: 5),
            Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }

  Widget _missionCard() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.eco_rounded,
            size: 32,
            color: AppColors.primary,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Your mission: reach farmers, connect knowledge, '
              'and strengthen agricultural collaboration.',
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =========================================================
// PROFILE POPUP ANCHORED TO THE USER ICON
// =========================================================

class AgentProfilePopup extends StatelessWidget {
  final VoidCallback onLogout;
  final ValueChanged<String> onAction;

  const AgentProfilePopup({
    super.key,
    required this.onLogout,
    required this.onAction,
  });

  Widget _detail(
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            icon,
            size: 19,
            color: AppColors.primary,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _action(
    BuildContext context,
    IconData icon,
    String label,
  ) {
    return InkWell(
      onTap: () => onAction('$label is a demo option.'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(
              icon,
              size: 19,
              color: AppColors.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 310,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    radius: 27,
                    backgroundColor: AppColors.primaryLight,
                    child: Icon(
                      Icons.person,
                      size: 30,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 11),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Demo Agent',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Community Agricultural Agent',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          '● Demo Account',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.success,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 19),
                  ),
                ],
              ),

              const Divider(height: 24),

              const Text(
                'Personal Information',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 7),

              _detail(
                Icons.badge_outlined,
                'Agent ID',
                'AG-DEMO-001',
              ),
              _detail(
                Icons.person_outline,
                'Full Name',
                'Demo Agent',
              ),
              _detail(
                Icons.email_outlined,
                'Email',
                'agent@example.com',
              ),
              _detail(
                Icons.phone_outlined,
                'Phone',
                '+251 900 000 000',
              ),
              _detail(
                Icons.location_on_outlined,
                'Assigned Location',
                'Injibara, Ethiopia',
              ),
              _detail(
                Icons.work_outline,
                'Role',
                'Community Agricultural Agent',
              ),

              const Divider(height: 22),

              const Text(
                'Account Preferences',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 5),

              _action(
                context,
                Icons.notifications_outlined,
                'Notifications',
              ),
              _action(
                context,
                Icons.settings_outlined,
                'Settings',
              ),
              _action(
                context,
                Icons.language_outlined,
                'Language',
              ),
              _action(
                context,
                Icons.help_outline,
                'Help and Support',
              ),

              const Divider(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onLogout,
                  icon: const Icon(
                    Icons.logout_rounded,
                    size: 18,
                  ),
                  label: const Text(
                    'Logout',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFEEEE),
                    foregroundColor: AppColors.error,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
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

// =========================================================
// DASHBOARD IMPACT CARD
// =========================================================

class _ImpactCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final Color background;

  const _ImpactCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 23,
            backgroundColor: background,
            child: Icon(
              icon,
              color: color,
              size: 25,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  label,
                  maxLines: 2,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
