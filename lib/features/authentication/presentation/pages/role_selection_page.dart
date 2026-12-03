import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/core/constants/app_dimensions.dart';
import 'package:mobile_app/core/widgets/primary_button.dart';
import 'package:mobile_app/models/user_role.dart';

import 'signup_form_page.dart';

class RoleSelectionPage extends StatefulWidget {
  final String? initialName;
  final String? initialEmail;
  final String? initialPassword;

  const RoleSelectionPage({
    super.key,
    this.initialName,
    this.initialEmail,
    this.initialPassword,
  });

  @override
  State<RoleSelectionPage> createState() => _RoleSelectionPageState();
}

class _RoleSelectionPageState extends State<RoleSelectionPage>
    with TickerProviderStateMixin {
  UserRole? _selectedRole;
  late AnimationController _fadeController;
  late AnimationController _staggerController;
  late Animation<double> _fadeAnimation;

  static final List<_RoleCardData> _roles = [
    _RoleCardData(
      role: UserRole.farmer,
      title: 'Farmer',
      subtitle: 'Grow & sell crops, livestock',
      description:
          'Cultivate land, raise animals, sell produce, get expert advice, buy inputs',
      icon: Icons.agriculture_rounded,
      benefits: [
        'Marketplace access',
        'Expert consultations',
        'Input suppliers',
        'Direct buyers',
      ],
      estimatedUsers: '2.1M+ farmers',
    ),
    _RoleCardData(
      role: UserRole.agent,
      subtitle: 'Support farmers in the field',
      title: 'Field Agent',
      description:
          'Register farmers, conduct field visits, coordinate with experts, submit reports',
      icon: Icons.support_agent_rounded,
      benefits: [
        'Farmer management',
        'Field visit scheduling',
        'Expert coordination',
        'Analytics dashboard',
      ],
      estimatedUsers: '5,000+ agents',
    ),
    _RoleCardData(
      role: UserRole.supplier,
      subtitle: 'Sell farm inputs & equipment',
      title: 'Supplier',
      description:
          'List seeds, fertilizers, equipment, manage inventory, fulfill orders',
      icon: Icons.storefront_rounded,
      benefits: [
        'Inventory management',
        'Order fulfillment',
        'Farmer/buyer chat',
        'Sales analytics',
      ],
      estimatedUsers: '1,200+ suppliers',
    ),
    _RoleCardData(
      role: UserRole.trader,
      subtitle: 'Trade agricultural products',
      title: 'Trader',
      description:
          'Buy from farmers, sell to buyers, manage trades, access market prices',
      icon: Icons.local_shipping_rounded,
      benefits: [
        'Marketplace access',
        'Trade management',
        'Price intelligence',
        'Logistics coordination',
      ],
      estimatedUsers: '800+ traders',
    ),
    _RoleCardData(
      role: UserRole.expert,
      subtitle: 'Provide professional advice',
      title: 'Agricultural Expert',
      description:
          'Answer farmer questions, conduct consultations, share knowledge',
      icon: Icons.science_rounded,
      benefits: [
        'Consultation platform',
        'Knowledge sharing',
        'Farmer network',
        'Professional profile',
      ],
      estimatedUsers: '300+ experts',
    ),
    _RoleCardData(
      role: UserRole.buyer,
      subtitle: 'Buy agricultural products',
      title: 'Buyer',
      description:
          'Source products directly, place orders, track deliveries, manage procurement',
      icon: Icons.shopping_basket_rounded,
      benefits: [
        'Direct sourcing',
        'Order tracking',
        'Supplier chat',
        'Procurement analytics',
      ],
      estimatedUsers: '400+ buyers',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _staggerController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOutCubic,
    );
    _fadeController.forward();
    _staggerController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _staggerController.dispose();
    super.dispose();
  }

  void _selectRole(UserRole role) {
    HapticFeedback.selectionClick();
    setState(() => _selectedRole = role);
  }

  void _continueToSignup() {
    if (_selectedRole == null) return;
    HapticFeedback.mediumImpact();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SignupFormPage(
          selectedRole: _selectedRole!,
          initialName: widget.initialName,
          initialEmail: widget.initialEmail,
          initialPassword: widget.initialPassword,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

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
        title: Text(
          'Create Account',
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.spacing20,
                  AppDimensions.spacing8,
                  AppDimensions.spacing20,
                  AppDimensions.spacing24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Who are you?',
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacing4),
                    Text(
                      'Select your role to customize your AgroLink experience',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacing16,
              ),
              sliver: SliverList.separated(
                itemCount: _roles.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppDimensions.spacing12),
                itemBuilder: (context, index) {
                  final roleData = _roles[index];
                  final isSelected = _selectedRole == roleData.role;
                  return _AnimatedRoleCard(
                    roleData: roleData,
                    isSelected: isSelected,
                    index: index,
                    staggerController: _staggerController,
                    onTap: () => _selectRole(roleData.role),
                  );
                },
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.spacing16,
                  AppDimensions.spacing24,
                  AppDimensions.spacing16,
                  AppDimensions.spacing32,
                ),
                child: PrimaryButton(
                  label: 'Continue',
                  icon: Icons.arrow_forward_rounded,
                  isExpanded: true,
                  onPressed: _selectedRole == null ? null : _continueToSignup,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleCardData {
  final UserRole role;
  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
  final List<String> benefits;
  final String estimatedUsers;

  const _RoleCardData({
    required this.role,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.benefits,
    required this.estimatedUsers,
  });
}

class _AnimatedRoleCard extends StatefulWidget {
  final _RoleCardData roleData;
  final bool isSelected;
  final int index;
  final AnimationController staggerController;
  final VoidCallback onTap;

  const _AnimatedRoleCard({
    required this.roleData,
    required this.isSelected,
    required this.index,
    required this.staggerController,
    required this.onTap,
  });

  @override
  State<_AnimatedRoleCard> createState() => _AnimatedRoleCardState();
}

class _AnimatedRoleCardState extends State<_AnimatedRoleCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeOutCubic),
    );

    final staggerDelay = widget.index * 100;
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: widget.staggerController,
            curve: Interval(
              staggerDelay / 1000,
              (staggerDelay + 400) / 1000,
              curve: Curves.easeOutCubic,
            ),
          ),
        );

    _fadeAnimation = CurvedAnimation(
      parent: widget.staggerController,
      curve: Interval(
        staggerDelay / 1000,
        (staggerDelay + 400) / 1000,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  void _onTapDown(_) => _scaleController.forward();
  void _onTapUp(_) => _scaleController.reverse();
  void _onTapCancel() => _scaleController.reverse();

  @override
  Widget build(BuildContext context) {
    final roleData = widget.roleData;
    final isSelected = widget.isSelected;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              onTapDown: _onTapDown,
              onTapUp: _onTapUp,
              onTapCancel: _onTapCancel,
              borderRadius: BorderRadius.circular(AppDimensions.radius16),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.all(AppDimensions.spacing16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimensions.radius16),
                  border: Border.all(
                    color: isSelected ? roleData.role.color : AppColors.border,
                    width: isSelected ? 2.5 : 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: roleData.role.color.withValues(alpha: 0.15),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                roleData.role.color.withValues(alpha: 0.15),
                                roleData.role.color.withValues(alpha: 0.05),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(
                              AppDimensions.radius12,
                            ),
                            border: Border.all(
                              color: roleData.role.color.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Icon(
                            roleData.icon,
                            color: roleData.role.color,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: AppDimensions.spacing12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                roleData.title,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                roleData.subtitle,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: roleData.role.color,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected
                                ? roleData.role.color
                                : Colors.transparent,
                            border: Border.all(
                              color: isSelected
                                  ? roleData.role.color
                                  : AppColors.border,
                              width: 2,
                            ),
                          ),
                          child: isSelected
                              ? const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 16,
                                )
                              : null,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.spacing12),
                    Text(
                      roleData.description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacing12),
                    Wrap(
                      spacing: AppDimensions.spacing6,
                      runSpacing: AppDimensions.spacing6,
                      children: roleData.benefits.map((benefit) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.spacing10,
                            vertical: AppDimensions.spacing4,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? roleData.role.lightColor
                                : AppColors.background,
                            borderRadius: BorderRadius.circular(
                              AppDimensions.radius8,
                            ),
                            border: Border.all(
                              color: isSelected
                                  ? roleData.role.color.withValues(alpha: 0.3)
                                  : AppColors.border,
                            ),
                          ),
                          child: Text(
                            benefit,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: isSelected
                                      ? roleData.role.color
                                      : AppColors.textSecondary,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppDimensions.spacing10),
                    Row(
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          roleData.estimatedUsers,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                        const Spacer(),
                        if (isSelected)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppDimensions.spacing10,
                              vertical: AppDimensions.spacing4,
                            ),
                            decoration: BoxDecoration(
                              color: roleData.role.color,
                              borderRadius: BorderRadius.circular(
                                AppDimensions.radius8,
                              ),
                            ),
                            child: Text(
                              'Selected',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
