import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../data/auth_provider.dart';
import 'role_selection_page.dart';
import '../../../home/presentation/pages/role_based_main_page.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _fillDemo(String email) {
    setState(() {
      _emailCtrl.text = email;
      _passCtrl.text = '1234'; // Demo password
    });
  }

  Future<void> _handleLogin() async {
    final auth = ref.read(authProvider.notifier);
    final ok = await auth.login(_emailCtrl.text.trim(), _passCtrl.text);

    if (!mounted) return;

    if (ok) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RoleBasedMainPage()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid email or password'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authProvider).isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              const Icon(Icons.agriculture, size: 56, color: AppColors.primary),
              const SizedBox(height: 16),
              const Text(
                'Welcome to AgroLink',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Login to continue',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Demo mode · Use a demo account below. No real orders or payments are processed.',
                  style: TextStyle(
                    color: AppColors.primaryDark,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              CustomTextField(
                label: 'Email',
                hint: 'Select a demo account below',
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.email_outlined,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Password',
                hint: 'Enter password',
                controller: _passCtrl,
                obscureText: _obscure,
                prefixIcon: Icons.lock_outline,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Login',
                onPressed: _handleLogin,
                isLoading: isLoading,
              ),
              const SizedBox(height: 32),
              const Text(
                'Quick demo login:',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  // Using exact emails from your demo_users.dart
                  _DemoChip(
                    'Farmer (Abebe)',
                    'abebe.kebede@demo.agrolink.et',
                    _fillDemo,
                  ),
                  _DemoChip(
                    'Buyer (Meron)',
                    'meron@addisfoodprocessing.com',
                    _fillDemo,
                  ),
                  _DemoChip(
                    'Agent (Samuel)',
                    'samuel.bekele@moa.gov.et',
                    _fillDemo,
                  ),
                  _DemoChip(
                    'Supplier (Tadesse)',
                    'tadesse@ethioagriinputs.com',
                    _fillDemo,
                  ),
                  _DemoChip(
                    'Trader (Yonas)',
                    'yonas@ethiopiagraintrade.com',
                    _fillDemo,
                  ),
                  _DemoChip(
                    'Expert (Dr. Abebe)',
                    'abebe.mekonnen@eiar.gov.et',
                    _fillDemo,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Center(
                child: TextButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const RoleSelectionPage(),
                    ),
                  ),
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: const Text('Create a demo account'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DemoChip extends StatelessWidget {
  final String label;
  final String email;
  final void Function(String) onTap;

  const _DemoChip(this.label, this.email, this.onTap);

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label),
      onPressed: () => onTap(email),
      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
      labelStyle: const TextStyle(
        color: AppColors.primary,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
