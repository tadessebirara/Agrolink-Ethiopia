import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/pages/profile_page.dart';
import '../../../../shared/pages/help_page.dart';
import '../../../../features/authentication/data/auth_provider.dart';
import '../../../../features/authentication/presentation/pages/splash_screen.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final authState = ref.watch(authProvider);
    final user = authState.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppDimensions.spacing16),
          children: [
            if (user != null) ...[
              _buildSectionHeader(context, 'Account'),
              _buildSettingsTile(
                icon: Icons.person_rounded,
                title: 'Profile',
                subtitle: 'Manage your personal information',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ProfilePage(user: user)),
                ),
              ),
              _buildSettingsTile(
                icon: Icons.security_rounded,
                title: 'Password & Security',
                subtitle: 'Change password, enable 2FA',
                onTap: () => _showComingSoon(context),
              ),
              _buildSettingsTile(
                icon: Icons.notifications_rounded,
                title: 'Notifications',
                subtitle: 'Manage notification preferences',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NotificationsSettingsPage()),
                ),
              ),
            ],

            _buildSectionHeader(context, 'Preferences'),
            _buildSettingsTile(
              icon: Icons.language_rounded,
              title: 'Language',
              subtitle: 'English, Amharic, Afaan Oromoo',
              trailing: const Text('English', style: TextStyle(color: AppColors.textSecondary)),
              onTap: () => _showLanguageDialog(context),
            ),
            _buildSettingsTile(
              icon: Icons.dark_mode_rounded,
              title: 'Theme',
              subtitle: 'Light, Dark, System default',
              trailing: const Text('Light', style: TextStyle(color: AppColors.textSecondary)),
              onTap: () => _showComingSoon(context),
            ),
            _buildSettingsTile(
              icon: Icons.data_usage_rounded,
              title: 'Data Usage',
              subtitle: 'Manage data and storage',
              onTap: () => _showComingSoon(context),
            ),

            _buildSectionHeader(context, 'App'),
            _buildSettingsTile(
              icon: Icons.info_rounded,
              title: 'About AgroLink',
              subtitle: 'Version 1.0.0 (Demo)',
              onTap: () => _showAboutDialog(context),
            ),
            _buildSettingsTile(
              icon: Icons.help_rounded,
              title: 'Help & Support',
              subtitle: 'FAQs, contact us, feedback',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => HelpPage()),
              ),
            ),
            _buildSettingsTile(
              icon: Icons.privacy_tip_rounded,
              title: 'Privacy Policy',
              subtitle: 'Read our privacy policy',
              onTap: () => _showComingSoon(context),
            ),
            _buildSettingsTile(
              icon: Icons.description_rounded,
              title: 'Terms of Service',
              subtitle: 'Read our terms of service',
              onTap: () => _showComingSoon(context),
            ),

            const SizedBox(height: AppDimensions.spacing24),

            if (user != null) ...[
              PrimaryButton(
                label: 'Logout',
                icon: Icons.logout_rounded,
                isExpanded: true,
                onPressed: () => _confirmLogout(context, ref),
              ),
              const SizedBox(height: AppDimensions.spacing12),
              TextButton(
                onPressed: () => _confirmDeleteAccount(context),
                child: Text(
                  'Delete Account',
                  style: TextStyle(
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.spacing4,
        AppDimensions.spacing16,
        AppDimensions.spacing4,
        AppDimensions.spacing8,
      ),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: AppColors.textSecondary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(AppDimensions.radius10),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 12,
          color: AppColors.textSecondary,
        ),
      ),
      trailing: trailing ?? const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacing12,
        vertical: AppDimensions.spacing4,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radius12),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLanguageOption(context, 'English', 'en', true),
            _buildLanguageOption(context, 'አማርኛ', 'am', false),
            _buildLanguageOption(context, 'Afaan Oromoo', 'om', false),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption(BuildContext context, String name, String code, bool isSelected) {
    return ListTile(
      title: Text(name),
      trailing: isSelected ? const Icon(Icons.check, color: AppColors.primary) : null,
      onTap: () {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Language set to $name (demo)'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'AgroLink Ethiopia',
      applicationVersion: '1.0.0 (Demo)',
      applicationIcon: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF176A3A), Color(0xFF36A65D)],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.eco_rounded, color: Colors.white, size: 32),
      ),
      children: [
        const Text('Connecting Ethiopia\'s agricultural community'),
        const SizedBox(height: 16),
        const Text('Features:'),
        const Text('• Marketplace for farmers, traders, and buyers'),
        const Text('• Expert consultations and advice'),
        const Text('• Agricultural input suppliers'),
        const Text('• Field agent management'),
        const Text('• Real-time chat between all stakeholders'),
      ],
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Coming soon (demo)'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(authProvider.notifier).logout();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const SplashScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteAccount(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'This action is irreversible. All your data will be permanently deleted. '
          'Are you sure you want to continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Account deletion coming soon (demo)'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class NotificationsSettingsPage extends StatelessWidget {
  const NotificationsSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final toggles = [
      _NotificationToggle('Push Notifications', 'Receive push notifications', true),
      _NotificationToggle('New Messages', 'Get notified of new chat messages', true),
      _NotificationToggle('Order Updates', 'Track your orders and deliveries', true),
      _NotificationToggle('Expert Replies', 'When experts answer your questions', true),
      _NotificationToggle('Market Prices', 'Daily price updates for your crops', false),
      _NotificationToggle('Weather Alerts', 'Weather warnings for your area', true),
      _NotificationToggle('Weekly Digest', 'Summary of your week on AgroLink', false),
      _NotificationToggle('Promotions', 'Special offers and announcements', false),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(AppDimensions.spacing16),
          itemCount: toggles.length,
          itemBuilder: (context, index) {
            final toggle = toggles[index];
            return StatefulBuilder(
              builder: (context, setState) => Container(
                margin: const EdgeInsets.only(bottom: AppDimensions.spacing12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimensions.radius12),
                  border: Border.all(color: AppColors.border),
                ),
                child: SwitchListTile(
                  title: Text(
                    toggle.title,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    toggle.subtitle,
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  value: toggle.value,
                  onChanged: (value) => setState(() => toggle.value = value),
                  activeThumbColor: AppColors.primary,
                  contentPadding: const EdgeInsets.symmetric(horizontal: AppDimensions.spacing16),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NotificationToggle {
  final String title;
  final String subtitle;
  bool value;

  _NotificationToggle(this.title, this.subtitle, this.value);
}

class _FAQItem {
  final String question;
  final String answer;

  const _FAQItem(this.question, this.answer);
}