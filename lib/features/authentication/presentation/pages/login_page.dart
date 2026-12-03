import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/models/user_role.dart';

import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../home/presentation/pages/role_based_main_page.dart';
import '../../data/auth_provider.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage>
    with SingleTickerProviderStateMixin {
  final _loginFormKey = GlobalKey<FormState>();
  final _signupFormKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _signupEmailCtrl = TextEditingController();
  final _signupPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  UserRole? _selectedRole;
  bool _obscureLogin = true;
  bool _obscureSignup = true;
  bool _obscureConfirm = true;
  int _mobileTab = 0;
  late final AnimationController _entranceController;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..forward();
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _nameCtrl.dispose();
    _signupEmailCtrl.dispose();
    _signupPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    _phoneCtrl.dispose();
    _locationCtrl.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  void _fillDemo(String email) {
    setState(() {
      _emailCtrl.text = email;
      _passCtrl.text = '1234';
    });
  }

  Future<void> _handleLogin() async {
    if (!(_loginFormKey.currentState?.validate() ?? false)) return;

    final ok = await ref
        .read(authProvider.notifier)
        .login(_emailCtrl.text.trim(), _passCtrl.text);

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

  Future<void> _createAccount() async {
    if (!(_signupFormKey.currentState?.validate() ?? false)) return;

    if (_selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your account role.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final ok = await ref
        .read(authProvider.notifier)
        .signup(
          fullName: _nameCtrl.text.trim(),
          phoneNumber: _phoneCtrl.text.trim(),
          email: _signupEmailCtrl.text.trim(),
          location: _locationCtrl.text.trim(),
          role: _selectedRole!,
          password: _signupPassCtrl.text,
        );

    if (!mounted) return;

    if (ok) {
      ref.read(authProvider.notifier).logout();
      setState(() {
        _mobileTab = 0;
        _emailCtrl.text = _signupEmailCtrl.text.trim();
        _passCtrl.text = _signupPassCtrl.text;
        _nameCtrl.clear();
        _signupEmailCtrl.clear();
        _signupPassCtrl.clear();
        _confirmPassCtrl.clear();
        _phoneCtrl.clear();
        _locationCtrl.clear();
        _selectedRole = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created successfully. Please sign in.'),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not create the account. Check the details and try again.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _showForgotPassword() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.mark_email_read_outlined,
          color: AppColors.primary,
        ),
        title: const Text('Reset your password'),
        content: const Text(
          'For this demo, select a demo account and sign in with the demo password: 1234.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authProvider).isLoading;

    return Scaffold(
      backgroundColor: const Color(0xFFEAF0EB),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 900;
            if (!wide) return _buildMobile(context, isLoading);

            return FadeTransition(
              opacity: CurvedAnimation(
                parent: _entranceController,
                curve: Curves.easeOutCubic,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1240),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Container(
                      constraints: const BoxConstraints(maxHeight: 820),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: const Color(0xFFDDE7DF)),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1A193326),
                            blurRadius: 30,
                            offset: Offset(0, 12),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Row(
                        children: [
                          Expanded(
                            flex: 46,
                            child: _buildLoginPanel(isLoading),
                          ),
                          const VerticalDivider(width: 1, thickness: 1),
                          Expanded(flex: 54, child: _buildCreatePanel()),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMobile(BuildContext context, bool isLoading) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: Container(
            height: 48,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                _buildMobileTab('Login', 0),
                _buildMobileTab('Create account', 1),
              ],
            ),
          ),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.03, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: _mobileTab == 0
                ? KeyedSubtree(
                    key: const ValueKey('login'),
                    child: _buildLoginPanel(isLoading, mobile: true),
                  )
                : KeyedSubtree(
                    key: const ValueKey('create'),
                    child: _buildCreatePanel(mobile: true),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileTab(String label, int index) {
    final selected = _mobileTab == index;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: () => setState(() => _mobileTab = index),
          borderRadius: BorderRadius.circular(10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginPanel(bool isLoading, {bool mobile = false}) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        mobile ? 20 : 56,
        mobile ? 16 : 48,
        mobile ? 20 : 56,
        32,
      ),
      child: Form(
        key: _loginFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _BrandMark(),
            SizedBox(height: mobile ? 24 : 32),
            Text(
              'Welcome back',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'Sign in to manage your agricultural network.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 28),
            CustomTextField(
              label: 'Email or username',
              hint: 'Select or enter a demo account',
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icons.email_outlined,
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return 'Please enter your email.';
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
                  return 'Enter a valid email address.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Password',
              hint: 'Enter your password',
              controller: _passCtrl,
              obscureText: _obscureLogin,
              prefixIcon: Icons.lock_outline,
              textInputAction: TextInputAction.done,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your password.';
                }
                if (value.length < 4) {
                  return 'Password must be at least 4 characters.';
                }
                return null;
              },
              suffixIcon: IconButton(
                tooltip: _obscureLogin ? 'Show password' : 'Hide password',
                icon: Icon(
                  _obscureLogin
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
                onPressed: () => setState(() => _obscureLogin = !_obscureLogin),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _showForgotPassword,
                child: const Text('Forgot password?'),
              ),
            ),
            const SizedBox(height: 8),
            PrimaryButton(
              label: 'Sign in',
              icon: Icons.arrow_forward_rounded,
              isExpanded: true,
              isLoading: isLoading,
              onPressed: isLoading ? null : _handleLogin,
            ),
            const SizedBox(height: 28),
            const Text(
              'Try a demo account',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: const [
                _DemoChip('Farmer', 'abebe.kebede@demo.agrolink.et'),
                _DemoChip('Buyer', 'meron@addisfoodprocessing.com'),
                _DemoChip('Agent', 'samuel.bekele@moa.gov.et'),
                _DemoChip('Supplier', 'tadesse@ethioagriinputs.com'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCreatePanel({bool mobile = false}) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        mobile ? 20 : 56,
        mobile ? 16 : 48,
        mobile ? 20 : 56,
        32,
      ),
      child: Form(
        key: _signupFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.person_add_alt_1_rounded,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'New to AgroLink?',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const Text(
                        'Create your account',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            CustomTextField(
              label: 'Full name',
              hint: 'Enter your full name',
              controller: _nameCtrl,
              prefixIcon: Icons.person_outline_rounded,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Please enter your full name.'
                  : null,
            ),
            const SizedBox(height: 14),
            CustomTextField(
              label: 'Email address',
              hint: 'you@example.com',
              controller: _signupEmailCtrl,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icons.email_outlined,
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) {
                  return 'Please enter your email address.';
                }
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
                  return 'Enter a valid email address.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            CustomTextField(
              label: 'Password',
              hint: 'At least 6 characters',
              controller: _signupPassCtrl,
              obscureText: _obscureSignup,
              prefixIcon: Icons.lock_outline,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please create a password.';
                }
                if (value.length < 6) {
                  return 'Password must be at least 6 characters.';
                }
                return null;
              },
              suffixIcon: IconButton(
                tooltip: _obscureSignup ? 'Show password' : 'Hide password',
                icon: Icon(
                  _obscureSignup
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
                onPressed: () =>
                    setState(() => _obscureSignup = !_obscureSignup),
              ),
            ),
            const SizedBox(height: 14),
            CustomTextField(
              label: 'Confirm password',
              hint: 'Re-enter your password',
              controller: _confirmPassCtrl,
              obscureText: _obscureConfirm,
              prefixIcon: Icons.lock_reset_rounded,
              textInputAction: TextInputAction.done,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please confirm your password.';
                }
                if (value != _signupPassCtrl.text) {
                  return 'Passwords do not match.';
                }
                return null;
              },
              suffixIcon: IconButton(
                tooltip: _obscureConfirm ? 'Show password' : 'Hide password',
                icon: Icon(
                  _obscureConfirm
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
                onPressed: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
              ),
            ),
            const SizedBox(height: 14),
            CustomTextField(
              label: 'Phone number',
              hint: '+251 9XX XXX XXX',
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              prefixIcon: Icons.phone_outlined,
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) {
                  return 'Please enter your phone number.';
                }
                if (text.length < 10) {
                  return 'Please enter a valid phone number.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            CustomTextField(
              label: 'Location',
              hint: 'e.g., Bahir Dar, Amhara',
              controller: _locationCtrl,
              prefixIcon: Icons.location_on_outlined,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Please enter your location.'
                  : null,
            ),
            const SizedBox(height: 18),
            const Text(
              'Choose your role',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: UserRole.values.map((role) {
                final selected = _selectedRole == role;
                return ChoiceChip(
                  label: Text(role.label),
                  avatar: Icon(
                    role.icon,
                    size: 17,
                    color: selected ? role.color : AppColors.textSecondary,
                  ),
                  selected: selected,
                  selectedColor: role.lightColor,
                  side: BorderSide(
                    color: selected ? role.color : AppColors.border,
                  ),
                  labelStyle: TextStyle(
                    color: selected ? role.color : AppColors.textPrimary,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                  onSelected: (_) => setState(() => _selectedRole = role),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),
            PrimaryButton(
              label: 'Create account',
              icon: Icons.person_add_alt_1_rounded,
              isExpanded: true,
              isLoading: ref.watch(authProvider).isLoading,
              onPressed: ref.watch(authProvider).isLoading
                  ? null
                  : _createAccount,
            ),
            const SizedBox(height: 14),
            const Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: 16,
                  color: AppColors.success,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Demo accounts stay local to this app.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.agriculture_rounded,
            color: Colors.white,
            size: 26,
          ),
        ),
        const SizedBox(width: 12),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AgroLink',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              'Ethiopia',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DemoChip extends StatelessWidget {
  final String label;
  final String email;

  const _DemoChip(this.label, this.email);

  @override
  Widget build(BuildContext context) {
    final state = context.findAncestorStateOfType<_LoginPageState>();
    return ActionChip(
      label: Text(label),
      avatar: const Icon(Icons.person_outline, size: 16),
      onPressed: state == null ? null : () => state._fillDemo(email),
      backgroundColor: AppColors.primaryLight,
      side: BorderSide.none,
      labelStyle: const TextStyle(
        color: AppColors.primaryDark,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
