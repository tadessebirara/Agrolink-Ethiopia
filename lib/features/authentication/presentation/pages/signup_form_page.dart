import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/core/constants/app_dimensions.dart';
import 'package:mobile_app/core/widgets/primary_button.dart';
import 'package:mobile_app/features/authentication/data/auth_provider.dart';
import 'package:mobile_app/models/user_role.dart';

class SignupFormPage extends ConsumerStatefulWidget {
  final UserRole selectedRole;
  final String? initialName;
  final String? initialEmail;
  final String? initialPassword;

  const SignupFormPage({
    super.key,
    required this.selectedRole,
    this.initialName,
    this.initialEmail,
    this.initialPassword,
  });

  @override
  ConsumerState<SignupFormPage> createState() => _SignupFormPageState();
}

class _SignupFormPageState extends ConsumerState<SignupFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _locationController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  final Set<String> _selectedInterests = {};
  final Set<String> _selectedSpecializations = {};
  final Set<String> _selectedCategories = {};

  late final List<String> _interests;
  late final List<String> _specializations;
  late final List<String> _categories;

  @override
  void initState() {
    super.initState();
    _interests = _getInterestsForRole(widget.selectedRole);
    _specializations = _getSpecializationsForRole(widget.selectedRole);
    _categories = _getCategoriesForRole(widget.selectedRole);

    // Set initial values if available
    if (widget.initialName != null) {
      _nameController.text = widget.initialName!;
    }
    if (widget.initialEmail != null) {
      _emailController.text = widget.initialEmail!;
    }
    if (widget.initialPassword != null) {
      _passwordController.text = widget.initialPassword!;
      _confirmPasswordController.text = widget.initialPassword!;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _locationController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  List<String> _getInterestsForRole(UserRole role) {
    switch (role) {
      case UserRole.farmer:
        return [
          'Crop Production',
          'Livestock',
          'Poultry',
          'Vegetables',
          'Fruit Production',
          'Coffee',
          'Beekeeping',
          'Fishery',
          'Agroforestry',
          'Organic Farming',
        ];
      case UserRole.agent:
        return [
          'Crop Production',
          'Livestock Extension',
          'Irrigation',
          'Soil Conservation',
          'Climate Smart Agriculture',
          'Post-Harvest Handling',
          'Market Linkages',
          'Farmer Training',
        ];
      case UserRole.supplier:
        return [
          'Seeds',
          'Fertilizers',
          'Pesticides',
          'Farm Equipment',
          'Irrigation Systems',
          'Organic Inputs',
          'Animal Feed',
          'Veterinary Products',
        ];
      case UserRole.trader:
        return [
          'Cereals & Grains',
          'Pulses & Legumes',
          'Oilseeds',
          'Coffee & Tea',
          'Spices',
          'Fruits & Vegetables',
          'Livestock Products',
          'Processed Foods',
        ];
      case UserRole.expert:
        return [
          'Crop Production',
          'Plant Pathology',
          'Soil Science',
          'Animal Health',
          'Agricultural Engineering',
          'Irrigation & Water Management',
          'Agribusiness',
          'Climate Adaptation',
        ];
      case UserRole.buyer:
        return [
          'Cereals & Grains',
          'Pulses & Legumes',
          'Oilseeds',
          'Coffee & Tea',
          'Spices',
          'Fruits & Vegetables',
          'Livestock Products',
          'Processed Foods',
        ];
    }
  }

  List<String> _getSpecializationsForRole(UserRole role) {
    switch (role) {
      case UserRole.agent:
        return [
          'Crop Production',
          'Livestock Extension',
          'Irrigation',
          'Soil Conservation',
          'Climate Smart Agriculture',
          'Post-Harvest Handling',
          'Market Linkages',
          'Farmer Training',
        ];
      case UserRole.expert:
        return [
          'Crop Production',
          'Plant Pathology',
          'Soil Science',
          'Animal Health',
          'Agricultural Engineering',
          'Irrigation & Water Management',
          'Agribusiness',
          'Climate Adaptation',
          'Horticulture',
          'Pest Management',
        ];
      default:
        return [];
    }
  }

  List<String> _getCategoriesForRole(UserRole role) {
    switch (role) {
      case UserRole.supplier:
        return [
          'Seeds',
          'Fertilizers',
          'Pesticides',
          'Farm Equipment',
          'Irrigation Systems',
          'Organic Inputs',
          'Animal Feed',
          'Veterinary Products',
        ];
      case UserRole.trader:
      case UserRole.buyer:
        return [
          'Cereals & Grains',
          'Pulses & Legumes',
          'Oilseeds',
          'Coffee & Tea',
          'Spices',
          'Fruits & Vegetables',
          'Livestock Products',
          'Processed Foods',
        ];
      default:
        return [];
    }
  }

  Future<void> _createAccount() async {
    if (!_formKey.currentState!.validate()) return;

    if ((widget.selectedRole == UserRole.farmer ||
            widget.selectedRole == UserRole.agent) &&
        _selectedInterests.isEmpty) {
      _showError('Please select at least one interest/specialization.');
      return;
    }

    if (widget.selectedRole == UserRole.expert &&
        _selectedSpecializations.isEmpty) {
      _showError('Please select at least one specialization.');
      return;
    }

    if ((widget.selectedRole == UserRole.supplier ||
            widget.selectedRole == UserRole.trader ||
            widget.selectedRole == UserRole.buyer) &&
        _selectedCategories.isEmpty) {
      _showError('Please select at least one product category.');
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() => _isLoading = true);

    final auth = ref.read(authProvider.notifier);
    final roleData = <String, dynamic>{};

    if (widget.selectedRole == UserRole.farmer) {
      roleData['interests'] = _selectedInterests.toList();
    } else if (widget.selectedRole == UserRole.agent) {
      roleData['specializations'] = _selectedSpecializations.toList();
    } else if (widget.selectedRole == UserRole.expert) {
      roleData['specializations'] = _selectedSpecializations.toList();
    } else if (widget.selectedRole == UserRole.supplier ||
        widget.selectedRole == UserRole.trader ||
        widget.selectedRole == UserRole.buyer) {
      roleData['categories'] = _selectedCategories.toList();
    }

    await auth.signup(
      fullName: _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      location: _locationController.text.trim(),
      role: widget.selectedRole,
      password: _passwordController.text,
      roleSpecificData: roleData,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    final currentUser = ref.read(authProvider).currentUser;
    if (currentUser != null) {
      _showSuccessAndNavigate();
    } else {
      _showError(
        'Could not create the demo account. Check your details and try again.',
      );
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radius12),
        ),
      ),
    );
  }

  void _showSuccessAndNavigate() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (context) => _SuccessBottomSheet(
        role: widget.selectedRole,
        onContinue: () {
          Navigator.pop(context);
          Navigator.popUntil(context, (route) => route.isFirst);
        },
      ),
    );
  }

  Widget _buildPasswordField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required bool obscureText,
    required VoidCallback onToggle,
    String? Function(String?)? validator,
    TextInputAction? textInputAction,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppDimensions.spacing8),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          validator: validator,
          textInputAction: textInputAction,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: const Icon(Icons.lock_outline_rounded),
            suffixIcon: IconButton(
              onPressed: onToggle,
              icon: Icon(
                obscureText
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChipSelection({
    required String title,
    required String subtitle,
    required List<String> options,
    required Set<String> selected,
    required Color color,
    required Color lightColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppDimensions.spacing4),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppDimensions.spacing12),
        Wrap(
          spacing: AppDimensions.spacing8,
          runSpacing: AppDimensions.spacing8,
          children: options.map((option) {
            final isSelected = selected.contains(option);
            return FilterChip(
              label: Text(option),
              selected: isSelected,
              showCheckmark: true,
              selectedColor: lightColor,
              checkmarkColor: color,
              labelStyle: TextStyle(
                color: isSelected ? color : AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              side: BorderSide(color: isSelected ? color : AppColors.border),
              onSelected: (value) {
                HapticFeedback.selectionClick();
                setState(() {
                  if (value) {
                    selected.add(option);
                  } else {
                    selected.remove(option);
                  }
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final role = widget.selectedRole;
    final color = role.color;
    final lightColor = role.lightColor;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: lightColor,
                borderRadius: BorderRadius.circular(AppDimensions.radius8),
              ),
              child: Icon(role.icon, color: color, size: 18),
            ),
            const SizedBox(width: AppDimensions.spacing8),
            Text(
              'Join as ${role.label}',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.spacing20,
              AppDimensions.spacing8,
              AppDimensions.spacing20,
              AppDimensions.spacing32,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Create your account',
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppDimensions.spacing4),
                Text(
                  'Fill in your details to get started on AgroLink',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppDimensions.spacing24),

                // Basic Info Fields
                _buildSectionHeader('Basic Information', textTheme),
                const SizedBox(height: AppDimensions.spacing16),

                _buildTextField(
                  label: 'Full Name',
                  hint: 'Enter your full name',
                  controller: _nameController,
                  prefixIcon: Icons.person_outline_rounded,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your full name.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppDimensions.spacing16),

                _buildTextField(
                  label: 'Phone Number',
                  hint: '+251 9XX XXX XXX',
                  controller: _phoneController,
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your phone number.';
                    }
                    if (value.trim().length < 10) {
                      return 'Please enter a valid phone number.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppDimensions.spacing16),

                _buildTextField(
                  label: 'Email Address',
                  hint: 'your@email.com',
                  controller: _emailController,
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your email address.';
                    }
                    if (!value.contains('@')) {
                      return 'Please enter a valid email.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppDimensions.spacing16),

                _buildTextField(
                  label: 'Location',
                  hint: 'e.g., Bahir Dar, Amhara',
                  controller: _locationController,
                  prefixIcon: Icons.location_on_outlined,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your location.';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: AppDimensions.spacing24),

                // Role-specific fields
                if (role == UserRole.farmer) ...[
                  _buildChipSelection(
                    title: 'Your Agricultural Interests',
                    subtitle: 'Select all areas that interest you',
                    options: _interests,
                    selected: _selectedInterests,
                    color: color,
                    lightColor: lightColor,
                  ),
                ] else if (role == UserRole.agent) ...[
                  _buildChipSelection(
                    title: 'Your Specializations',
                    subtitle: 'Select your areas of expertise',
                    options: _specializations,
                    selected: _selectedSpecializations,
                    color: color,
                    lightColor: lightColor,
                  ),
                ] else if (role == UserRole.expert) ...[
                  _buildChipSelection(
                    title: 'Your Specializations',
                    subtitle: 'Select your areas of professional expertise',
                    options: _specializations,
                    selected: _selectedSpecializations,
                    color: color,
                    lightColor: lightColor,
                  ),
                ] else if (role == UserRole.supplier ||
                    role == UserRole.trader ||
                    role == UserRole.buyer) ...[
                  _buildChipSelection(
                    title: role == UserRole.supplier
                        ? 'Product Categories You Supply'
                        : role == UserRole.trader
                        ? 'Trading Categories'
                        : 'Categories You Buy',
                    subtitle: 'Select all relevant categories',
                    options: _categories,
                    selected: _selectedCategories,
                    color: color,
                    lightColor: lightColor,
                  ),
                ],

                const SizedBox(height: AppDimensions.spacing24),

                // Password Fields
                _buildSectionHeader('Security', textTheme),
                const SizedBox(height: AppDimensions.spacing16),

                _buildPasswordField(
                  label: 'Password',
                  hint: 'Create a strong password',
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  onToggle: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please create a password.';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters.';
                    }
                    return null;
                  },
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppDimensions.spacing16),

                _buildPasswordField(
                  label: 'Confirm Password',
                  hint: 'Re-enter your password',
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirmPassword,
                  onToggle: () => setState(
                    () => _obscureConfirmPassword = !_obscureConfirmPassword,
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please confirm your password.';
                    }
                    if (value != _passwordController.text) {
                      return 'Passwords do not match.';
                    }
                    return null;
                  },
                  textInputAction: TextInputAction.done,
                ),

                const SizedBox(height: AppDimensions.spacing30),

                // Create Account Button
                PrimaryButton(
                  label: 'Create Account',
                  icon: Icons.person_add_alt_1_rounded,
                  isExpanded: true,
                  isLoading: _isLoading,
                  onPressed: _isLoading ? null : _createAccount,
                ),

                const SizedBox(height: AppDimensions.spacing20),

                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'Already have an account? Login',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: AppDimensions.spacing12),
                Center(
                  child: Text(
                    'AgroLink Ethiopia · Demo Version',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, TextTheme textTheme) {
    final role = widget.selectedRole;
    final color = role.color;
    final lightColor = role.lightColor;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacing12,
        vertical: AppDimensions.spacing8,
      ),
      decoration: BoxDecoration(
        color: lightColor,
        borderRadius: BorderRadius.circular(AppDimensions.radius12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: AppDimensions.spacing10),
          Text(
            title,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData prefixIcon,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppDimensions.spacing8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(prefixIcon),
          ),
        ),
      ],
    );
  }
}

class _SuccessBottomSheet extends StatefulWidget {
  final UserRole role;
  final VoidCallback onContinue;

  const _SuccessBottomSheet({required this.role, required this.onContinue});

  @override
  State<_SuccessBottomSheet> createState() => _SuccessBottomSheetState();
}

class _SuccessBottomSheetState extends State<_SuccessBottomSheet>
    with TickerProviderStateMixin {
  late final AnimationController _scaleController;
  late final AnimationController _checkController;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _checkAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 650),
      vsync: this,
    );
    _checkController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _scaleAnimation = CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    );
    _checkAnimation = CurvedAnimation(
      parent: _checkController,
      curve: Curves.easeOutCubic,
    );

    _scaleController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _checkController.forward();
    });

    HapticFeedback.lightImpact();
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _checkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final role = widget.role;
    final color = role.color;

    return Container(
      margin: const EdgeInsets.all(AppDimensions.spacing16),
      padding: const EdgeInsets.all(AppDimensions.spacing24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radius20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ScaleTransition(
            scale: _scaleAnimation,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withValues(alpha: 0.7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: AnimatedBuilder(
                animation: _checkAnimation,
                builder: (context, child) {
                  return CustomPaint(
                    painter: _CheckPainter(_checkAnimation.value),
                    size: const Size(80, 80),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.spacing20),
          Text(
            'Welcome to AgroLink!',
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimensions.spacing8),
          Text(
            'Your ${role.label} account has been created successfully. Start exploring the agricultural ecosystem.',
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimensions.spacing24),
          PrimaryButton(
            label: 'Get Started',
            icon: Icons.arrow_forward_rounded,
            isExpanded: true,
            onPressed: widget.onContinue,
          ),
        ],
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  final double progress;

  _CheckPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    const radius = 28.0;

    if (progress <= 0.5) {
      final circleProgress = progress * 2;
      final sweepAngle = 2 * 3.14159 * circleProgress;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -3.14159 / 2,
        sweepAngle,
        false,
        paint,
      );
    } else {
      canvas.drawCircle(center, radius, paint);

      final checkProgress = (progress - 0.5) * 2;
      final path = Path();
      path.moveTo(size.width * 0.28, size.height * 0.5);
      path.lineTo(size.width * 0.45, size.height * 0.68);
      path.lineTo(size.width * 0.72, size.height * 0.35);

      final checkPaint = Paint()
        ..color = Colors.white
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      final metrics = path.computeMetrics().first;
      final length = metrics.length * checkProgress;
      final extractPath = metrics.extractPath(0, length);
      canvas.drawPath(extractPath, checkPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
