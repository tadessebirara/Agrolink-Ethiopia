import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/core/constants/app_dimensions.dart';
import 'package:mobile_app/models/user.dart';
import 'package:mobile_app/features/authentication/data/auth_provider.dart';
import 'package:mobile_app/features/authentication/presentation/pages/splash_screen.dart';
import 'package:mobile_app/core/localization/language_provider.dart';
import 'package:mobile_app/features/shared/notifications_page.dart';

class _EditProfileDialog extends StatefulWidget {
  final User user;

  const _EditProfileDialog({required this.user});

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(
    text: widget.user.fullName,
  );
  late final _phoneController = TextEditingController(
    text: widget.user.phoneNumber,
  );
  late final _locationController = TextEditingController(
    text: widget.user.location,
  );

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      widget.user.copyWith(
        fullName: _nameController.text,
        phoneNumber: _phoneController.text,
        location: _locationController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Edit profile'),
    content: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Full name'),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone number'),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _locationController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Location'),
              validator: _required,
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _save, child: const Text('Save')),
    ],
  );

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? 'Please fill in this field.'
      : null;
}

class ProfilePage extends ConsumerWidget {
  final User user;

  const ProfilePage({super.key, required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider) ?? this.user;
    final textTheme = Theme.of(context).textTheme;
    final color = user.role.color;
    final lightColor = user.role.lightColor;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.spacing16),
          child: Column(
            children: [
              // Profile Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppDimensions.spacing20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color.withValues(alpha: 0.1),
                      color.withValues(alpha: 0.02),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppDimensions.radius16),
                  border: Border.all(color: color.withValues(alpha: 0.2)),
                ),
                child: Column(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: lightColor,
                          child: user.profileImageUrl != null
                              ? ClipOval(
                                  child: Image.network(
                                    user.profileImageUrl!,
                                    width: 100,
                                    height: 100,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Text(
                                  user.initials,
                                  style: TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: color,
                                  ),
                                ),
                        ),
                        if (user.isVerified)
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.surface,
                                  width: 3,
                                ),
                              ),
                              child: const Icon(
                                Icons.verified,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.spacing12),
                    Text(
                      user.fullName,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacing4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.spacing12,
                        vertical: AppDimensions.spacing4,
                      ),
                      decoration: BoxDecoration(
                        color: lightColor,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radius20,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(user.role.icon, size: 14, color: color),
                          const SizedBox(width: 4),
                          Text(
                            user.role.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacing8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildInfoChip(
                          Icons.phone_rounded,
                          user.phoneNumber,
                          color,
                        ),
                        const SizedBox(width: AppDimensions.spacing12),
                        _buildInfoChip(
                          Icons.location_on_rounded,
                          user.location,
                          color,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimensions.spacing24),

              // Account Info Section
              _buildSectionCard(context, 'Account Information', [
                _buildInfoRow('Email', user.email),
                _buildInfoRow('Role', user.role.label),
                _buildInfoRow('Member Since', _formatDate(user.createdAt)),
                _buildInfoRow(
                  'Last Active',
                  user.lastLoginAt != null
                      ? _formatDateTime(user.lastLoginAt!)
                      : 'Never',
                ),
                _buildInfoRow('Status', user.isActive ? 'Active' : 'Inactive'),
                _buildInfoRow('Verified', user.isVerified ? 'Yes' : 'No'),
              ]),

              const SizedBox(height: AppDimensions.spacing16),

              // Role-specific info
              if (user.roleSpecificData.isNotEmpty) ...[
                _buildSectionCard(
                  context,
                  '${user.role.label} Details',
                  user.roleSpecificData.entries
                      .map(
                        (e) => _buildInfoRow(
                          _formatKey(e.key),
                          e.value.toString(),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: AppDimensions.spacing16),
              ],

              // Actions
              _buildSectionCard(context, 'Actions', [
                _buildActionTile(
                  Icons.edit_rounded,
                  'Edit Profile',
                  'Update your personal information',
                  () => _editProfile(context, user, ref),
                ),
                _buildActionTile(
                  Icons.security_rounded,
                  'Change Password',
                  'Update your account password',
                  () => _changePassword(context),
                ),
                _buildActionTile(
                  Icons.notifications_rounded,
                  'Notifications',
                  'View your demo updates',
                  () => _notificationSettings(context),
                ),
                _buildActionTile(
                  Icons.language_rounded,
                  'Language',
                  'Change app language',
                  () => _languageSettings(context, ref),
                ),
              ]),

              const SizedBox(height: AppDimensions.spacing16),

              // Danger Zone
              _buildSectionCard(context, 'Danger Zone', [
                _buildActionTile(
                  Icons.logout_rounded,
                  'Logout',
                  'Sign out of your account',
                  () => _logout(context, ref),
                  isDestructive: true,
                ),
                _buildActionTile(
                  Icons.delete_forever_rounded,
                  'Reset Demo Session',
                  'End this temporary demo profile',
                  () => _deleteAccount(context, ref),
                  isDestructive: true,
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacing12,
        vertical: AppDimensions.spacing8,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radius20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard(
    BuildContext context,
    String title,
    List<Widget> children,
  ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radius16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.spacing16,
              AppDimensions.spacing16,
              AppDimensions.spacing16,
              0,
            ),
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.spacing8),
          ...children,
          const SizedBox(height: AppDimensions.spacing8),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.spacing16,
        AppDimensions.spacing8,
        AppDimensions.spacing16,
        AppDimensions.spacing8,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: AppDimensions.spacing12),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    final color = isDestructive ? AppColors.error : AppColors.textPrimary;
    final iconColor = isDestructive ? AppColors.error : AppColors.textSecondary;

    return ListTile(
      leading: Icon(icon, color: iconColor),
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.w500, color: color),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
      ),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacing16,
        vertical: AppDimensions.spacing4,
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatDateTime(DateTime date) {
    return '${_formatDate(date)} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _formatKey(String key) {
    return key
        .split('_')
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }

  Future<void> _editProfile(
    BuildContext context,
    User user,
    WidgetRef ref,
  ) async {
    final updated = await showDialog<User>(
      context: context,
      builder: (_) => _EditProfileDialog(user: user),
    );
    if (updated == null || !context.mounted) return;
    final saved = ref
        .read(authProvider.notifier)
        .updateProfile(
          fullName: updated.fullName,
          phoneNumber: updated.phoneNumber,
          location: updated.location,
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? 'Profile updated for this demo session.'
              : 'Profile could not be updated.',
        ),
      ),
    );
  }

  void _changePassword(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Demo sign-in security'),
        content: const Text(
          'This app uses simulated sign-in and does not store passwords. The password field only checks demo input, so there is no password to change.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _notificationSettings(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const NotificationsPage()));
  }

  void _languageSettings(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.read(appLocaleProvider);
    showDialog<Locale>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Language'),
        children: [
          _profileLanguageOption(
            dialogContext,
            'English',
            const Locale('en'),
            currentLocale,
          ),
          _profileLanguageOption(
            dialogContext,
            '\u12a0\u121b\u122d\u129b',
            const Locale('am'),
            currentLocale,
          ),
        ],
      ),
    ).then((locale) {
      if (locale != null && context.mounted) {
        ref.read(appLocaleProvider.notifier).state = locale;
      }
    });
  }

  Widget _profileLanguageOption(
    BuildContext context,
    String label,
    Locale locale,
    Locale currentLocale,
  ) => SimpleDialogOption(
    onPressed: () => Navigator.pop(context, locale),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        if (locale.languageCode == currentLocale.languageCode)
          const Icon(Icons.check, color: AppColors.primary),
      ],
    ),
  );

  void _logout(BuildContext context, WidgetRef ref) {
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

  void _deleteAccount(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset demo session'),
        content: const Text(
          'This ends the current temporary demo profile. It does not delete a real account or server data.',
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
