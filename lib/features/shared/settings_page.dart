import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/core/constants/app_dimensions.dart';
import 'package:mobile_app/core/widgets/primary_button.dart';
import 'package:mobile_app/features/shared/profile_page.dart';
import 'package:mobile_app/features/shared/help_page.dart';
import 'package:mobile_app/features/authentication/data/auth_provider.dart';
import 'package:mobile_app/features/authentication/presentation/pages/splash_screen.dart';
import 'package:mobile_app/core/localization/language_provider.dart';
import 'package:mobile_app/features/shared/preferences_provider.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.currentUser;
    final locale = ref.watch(appLocaleProvider);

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
                onTap: () => _showSecurityInfo(context),
              ),
              _buildSettingsTile(
                icon: Icons.notifications_rounded,
                title: 'Notifications',
                subtitle: 'Manage notification preferences',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NotificationsSettingsPage(),
                  ),
                ),
              ),
            ],

            _buildSectionHeader(context, 'Preferences'),
            _buildSettingsTile(
              icon: Icons.language_rounded,
              title: 'Language',
              subtitle: 'Choose the language used in this demo',
              trailing: Text(
                locale.languageCode == 'am' ? 'አማርኛ' : 'English',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              onTap: () => _showLanguageDialog(context, ref, locale),
            ),
            _buildSettingsTile(
              icon: Icons.dark_mode_rounded,
              title: 'Theme',
              subtitle: 'The demo currently uses a light appearance',
              trailing: const Text(
                'Light',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              onTap: () => _showThemeInfo(context),
            ),
            _buildSettingsTile(
              icon: Icons.data_usage_rounded,
              title: 'Data Usage',
              subtitle: 'Manage data and storage',
              onTap: () => _showDataUsageInfo(context),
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
              onTap: () => _showInformationDialog(
                context,
                'Privacy in this demo',
                'This demo keeps sample actions in memory on this device. Avoid entering real private, financial, or health information. No backend account or cloud storage is connected.',
              ),
            ),
            _buildSettingsTile(
              icon: Icons.description_rounded,
              title: 'Terms of Service',
              subtitle: 'Read our terms of service',
              onTap: () => _showInformationDialog(
                context,
                'Demo terms',
                'AgroLink is shown here as a non-production demo. Listings, requests, messages, and profile updates are simulated and do not create real orders, payments, or service commitments.',
              ),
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
                onPressed: () => _confirmDeleteAccount(context, ref),
                child: Text(
                  'Reset Demo Session',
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
        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
      ),
      trailing:
          trailing ??
          const Icon(Icons.chevron_right, color: AppColors.textSecondary),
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

  void _showLanguageDialog(
    BuildContext context,
    WidgetRef ref,
    Locale currentLocale,
  ) {
    showDialog<Locale>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLanguageOption(
              dialogContext,
              'English',
              const Locale('en'),
              currentLocale,
            ),
            _buildLanguageOption(
              dialogContext,
              '\u12a0\u121b\u122d\u129b',
              const Locale('am'),
              currentLocale,
            ),
          ],
        ),
      ),
    ).then((locale) {
      if (locale != null && context.mounted) {
        ref.read(appLocaleProvider.notifier).state = locale;
      }
    });
  }

  Widget _buildLanguageOption(
    BuildContext context,
    String name,
    Locale locale,
    Locale currentLocale,
  ) => ListTile(
    title: Text(name),
    trailing: locale.languageCode == currentLocale.languageCode
        ? const Icon(Icons.check, color: AppColors.primary)
        : null,
    onTap: () => Navigator.pop(context, locale),
  );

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

  void _showSecurityInfo(BuildContext context) => _showInformationDialog(
    context,
    'Demo sign-in security',
    'The demo does not store passwords or connect to an authentication service. Password input is only checked for a minimum length and cannot be changed here.',
  );

  void _showThemeInfo(BuildContext context) => _showInformationDialog(
    context,
    'Appearance',
    'This demo uses a consistent light color palette across role dashboards and workflows.',
  );

  void _showDataUsageInfo(BuildContext context) => _showInformationDialog(
    context,
    'Data and storage',
    'Demo profile updates, listings, messages, and requests are held in memory and reset when the app session ends. Images may load from the internet; no image upload is available in this demo.',
  );

  void _showInformationDialog(
    BuildContext context,
    String title,
    String message,
  ) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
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

  void _confirmDeleteAccount(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset demo session'),
        content: const Text(
          'This ends the current temporary demo profile and returns to the welcome screen. It does not delete a real account or server data.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              ref.read(authProvider.notifier).reset();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute<void>(builder: (_) => const SplashScreen()),
                (route) => false,
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('End demo session'),
          ),
        ],
      ),
    );
  }
}

class NotificationsSettingsPage extends ConsumerStatefulWidget {
  const NotificationsSettingsPage({super.key});

  @override
  ConsumerState<NotificationsSettingsPage> createState() =>
      _NotificationsSettingsPageState();
}

class _NotificationsSettingsPageState
    extends ConsumerState<NotificationsSettingsPage> {
  static const toggles = [
    _NotificationToggle(
      'push',
      'Push Notifications',
      'Receive push notifications',
    ),
    _NotificationToggle(
      'messages',
      'New Messages',
      'Get notified of new chat messages',
    ),
    _NotificationToggle(
      'orders',
      'Order Updates',
      'Track your orders and deliveries',
    ),
    _NotificationToggle(
      'expert_replies',
      'Expert Replies',
      'When experts answer your questions',
    ),
    _NotificationToggle(
      'market_prices',
      'Market Prices',
      'Daily price updates for your crops',
    ),
    _NotificationToggle(
      'weather',
      'Weather Alerts',
      'Weather warnings for your area',
    ),
    _NotificationToggle(
      'weekly_digest',
      'Weekly Digest',
      'Summary of your week on AgroLink',
    ),
    _NotificationToggle(
      'promotions',
      'Promotions',
      'Special offers and announcements',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final preferences = ref.watch(demoNotificationPreferencesProvider);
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
          itemCount: toggles.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return const Padding(
                padding: EdgeInsets.only(bottom: AppDimensions.spacing16),
                child: Text(
                  'Choose the sample updates shown by this demo. Changes stay in memory for this session.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
              );
            }
            final toggle = toggles[index - 1];
            return Container(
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
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                value: preferences[toggle.key] ?? false,
                onChanged: (value) {
                  ref.read(demoNotificationPreferencesProvider.notifier).state =
                      {...preferences, toggle.key: value};
                },
                activeThumbColor: AppColors.primary,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spacing16,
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
  final String key;
  final String title;
  final String subtitle;

  const _NotificationToggle(this.key, this.title, this.subtitle);
}
