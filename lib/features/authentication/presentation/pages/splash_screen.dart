import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mobile_app/core/constants/app_colors.dart';

import 'login_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _pulseController;
  late final AnimationController _orbitController;
  late final AnimationController _floatController;
  late final AnimationController _backgroundController;

  int _currentPage = 0;

  final List<_OnboardingContent> _pages = const [
    _OnboardingContent(
      title: 'One Connected Agricultural Community',
      description:
          'Meet farmers, suppliers, traders, buyers, agents and agricultural experts in one connected ecosystem.',
      label: 'THE AGROLINK ECOSYSTEM',
    ),
    _OnboardingContent(
      title: 'Discover Markets & Trading Opportunities',
      description:
          'Help buyers and traders discover agricultural products, connect with farmers and explore market opportunities.',
      label: 'MARKETPLACE & TRADE',
    ),
    _OnboardingContent(
      title: 'Connect with Agricultural Suppliers',
      description:
          'Discover seeds, fertilizers, farm equipment and other agricultural inputs from suppliers.',
      label: 'AGRICULTURAL INPUTS',
    ),
    _OnboardingContent(
      title: 'Support Farmers Through Collaboration',
      description:
          'Connect farmers with agents and agricultural experts for guidance, knowledge and practical support.',
      label: 'EXPERTS & FARMER SUPPORT',
    ),
  ];

  final List<_Stakeholder> _stakeholders = const [
    _Stakeholder('Farmer', Icons.agriculture_rounded, Color(0xFF23834A)),
    _Stakeholder('Supplier', Icons.storefront_rounded, Color(0xFFE69A24)),
    _Stakeholder('Trader', Icons.local_shipping_rounded, Color(0xFF2878B5)),
    _Stakeholder('Expert', Icons.science_rounded, Color(0xFF8B65B5)),
    _Stakeholder('Agent', Icons.support_agent_rounded, Color(0xFF238C91)),
    _Stakeholder('Market', Icons.shopping_basket_rounded, Color(0xFFB87942)),
    _Stakeholder('Community', Icons.groups_rounded, Color(0xFF497AAB)),
    _Stakeholder('Knowledge', Icons.menu_book_rounded, Color(0xFF639B55)),
  ];

  final List<_ServiceHighlight> _services = const [
    _ServiceHighlight(
      title: 'Marketplace',
      subtitle: 'Products & trading',
      icon: Icons.storefront_rounded,
      color: Color(0xFF23834A),
      background: Color(0xFFE7F5E9),
    ),
    _ServiceHighlight(
      title: 'Expert Support',
      subtitle: 'Advice & solutions',
      icon: Icons.support_agent_rounded,
      color: Color(0xFF2878B5),
      background: Color(0xFFE7F1FB),
    ),
    _ServiceHighlight(
      title: 'Farm Inputs',
      subtitle: 'Suppliers & resources',
      icon: Icons.inventory_2_rounded,
      color: Color(0xFFE69A24),
      background: Color(0xFFFFF3DE),
    ),
    _ServiceHighlight(
      title: 'Collaboration',
      subtitle: 'Connect & share',
      icon: Icons.groups_rounded,
      color: Color(0xFF8B65B5),
      background: Color(0xFFF1EAF9),
    ),
  ];

  @override
  void initState() {
    super.initState();

    _pageController = PageController();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _pulseController.dispose();
    _orbitController.dispose();
    _floatController.dispose();
    _backgroundController.dispose();
    super.dispose();
  }

  // Every stakeholder and service opens the login page.
  void _openLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
    );
  }

  void _skip() => _openLogin();

  void _continue() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _openLogin();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: _buildBackground()),
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _pages.length,
                    onPageChanged: (index) {
                      setState(() => _currentPage = index);
                    },
                    itemBuilder: (context, index) {
                      return _buildPage(index);
                    },
                  ),
                ),
                _buildBottomControls(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------
  // BACKGROUND
  // -------------------------------------------------------

  Widget _buildBackground() {
    return AnimatedBuilder(
      animation: _backgroundController,
      builder: (context, child) {
        final value = _backgroundController.value;

        return Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFF1F7EF),
                    Color(0xFFFFFBE7),
                    AppColors.softMint,
                  ],
                ),
              ),
            ),
            Positioned(
              top: -100 + value * 30,
              right: -80,
              child: _BackgroundCircle(
                size: 270,
                color: const Color(0xFF78C98B).withValues(alpha: 0.16),
              ),
            ),
            Positioned(
              bottom: -100 + value * 25,
              left: -80,
              child: _BackgroundCircle(
                size: 260,
                color: const Color(0xFFFFC76A).withValues(alpha: 0.15),
              ),
            ),
            Positioned(
              top: 320,
              right: -60,
              child: _BackgroundCircle(
                size: 140,
                color: const Color(0xFF78BCEB).withValues(alpha: 0.10),
              ),
            ),
          ],
        );
      },
    );
  }

  // -------------------------------------------------------
  // HEADER
  // -------------------------------------------------------

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 6),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF176A3A), Color(0xFF65B96E)],
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(Icons.eco_rounded, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 10),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AgroLink',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryDark,
                ),
              ),
              Text(
                'ETHIOPIA',
                style: TextStyle(
                  fontSize: 9,
                  letterSpacing: 2.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const Spacer(),
          TextButton(onPressed: _skip, child: const Text('Skip')),
        ],
      ),
    );
  }

  // -------------------------------------------------------
  // PAGE CONTENT
  // -------------------------------------------------------

  Widget _buildPage(int index) {
    final content = _pages[index];

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 8),

                _buildIllustration(index),

                const SizedBox(height: 12),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    child: Column(
                      key: ValueKey(content.title),
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Text(
                            content.label,
                            style: const TextStyle(
                              fontSize: 9,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          content.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w900,
                            height: 1.2,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        const SizedBox(height: 9),
                        Text(
                          content.description,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.55,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 17),
                _buildServiceHighlights(),
                const SizedBox(height: 15),
              ],
            ),
          ),
        );
      },
    );
  }

  // -------------------------------------------------------
  // SELECT A DIFFERENT ILLUSTRATION FOR EACH PAGE
  // -------------------------------------------------------

  Widget _buildIllustration(int index) {
    switch (index) {
      case 0:
        return _buildEcosystemIllustration();
      case 1:
        return _buildTraderIllustration();
      case 2:
        return _buildSupplierIllustration();
      case 3:
        return _buildFarmerSupportIllustration();
      default:
        return _buildEcosystemIllustration();
    }
  }

  // -------------------------------------------------------
  // PAGE 1: ORIGINAL AGROLINK ECOSYSTEM
  // -------------------------------------------------------

  Widget _buildEcosystemIllustration() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = math.min(constraints.maxWidth, 360.0);
        final center = Offset(size / 2, size / 2);
        final radius = size * 0.355;

        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _ConnectionPainter(
                    center: center,
                    radius: radius,
                    count: _stakeholders.length,
                  ),
                ),
              ),
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _orbitController,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: _OrbitDotsPainter(
                        center: center,
                        radius: radius,
                        rotation: _orbitController.value * 2 * math.pi,
                      ),
                    );
                  },
                ),
              ),
              for (int i = 0; i < _stakeholders.length; i++)
                _buildStakeholder(_stakeholders[i], i, center, radius),
              Positioned(
                left: center.dx - 69,
                top: center.dy - 69,
                child: _buildCentralLogo(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCentralLogo() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Transform.scale(
          scale: 1 + _pulseController.value * 0.045,
          child: child,
        );
      },
      child: Container(
        width: 138,
        height: 138,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Colors.white, Color(0xFFE8F5E9)],
          ),
          border: Border.all(color: Colors.white, width: 4),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.2),
              blurRadius: 28,
              spreadRadius: 3,
            ),
          ],
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.eco_rounded, size: 36, color: AppColors.primary),
            SizedBox(height: 4),
            Text(
              'AgroLink',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: AppColors.primaryDark,
              ),
            ),
            Text(
              'ETHIOPIA',
              style: TextStyle(
                fontSize: 9,
                letterSpacing: 2.3,
                fontWeight: FontWeight.w800,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStakeholder(
    _Stakeholder stakeholder,
    int index,
    Offset center,
    double radius,
  ) {
    final angle = -math.pi / 2 + index * 2 * math.pi / _stakeholders.length;

    const width = 66.0;
    const height = 76.0;

    final x = center.dx + math.cos(angle) * radius - width / 2;
    final y = center.dy + math.sin(angle) * radius - height / 2;

    return Positioned(
      left: x,
      top: y,
      width: width,
      height: height,
      child: InkWell(
        onTap: _openLogin,
        borderRadius: BorderRadius.circular(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 49,
              height: 49,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: stakeholder.color.withValues(alpha: 0.45),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: stakeholder.color.withValues(alpha: 0.13),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(stakeholder.icon, color: stakeholder.color, size: 25),
            ),
            const SizedBox(height: 4),
            Text(
              stakeholder.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------
  // PAGE 2: TRADERS AND BUYERS
  // -------------------------------------------------------

  Widget _buildTraderIllustration() {
    return SizedBox(
      height: 320,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _illustrationCircle(size: 270, color: const Color(0xFFDCEFE4)),

          // Marketplace background.
          Positioned(
            top: 22,
            child: Container(
              width: 220,
              height: 245,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    blurRadius: 20,
                  ),
                ],
              ),
            ),
          ),

          // Product basket.
          Positioned(
            bottom: 44,
            child: _FloatingWidget(
              controller: _floatController,
              amplitude: 7,
              child: Container(
                width: 116,
                height: 116,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2D9A55), Color(0xFF176A3A)],
                  ),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.shopping_basket_rounded,
                  color: Colors.white,
                  size: 65,
                ),
              ),
            ),
          ),

          // Buyer card.
          Positioned(
            top: 37,
            left: 12,
            child: _FloatingWidget(
              controller: _floatController,
              amplitude: 9,
              child: const _MiniInfoCard(
                icon: Icons.person_search_rounded,
                title: 'Buyers',
                subtitle: 'Find products',
                color: Color(0xFF2878B5),
              ),
            ),
          ),

          // Trader card.
          Positioned(
            top: 37,
            right: 12,
            child: _FloatingWidget(
              controller: _floatController,
              amplitude: 8,
              reverse: true,
              child: const _MiniInfoCard(
                icon: Icons.local_shipping_rounded,
                title: 'Traders',
                subtitle: 'Explore markets',
                color: Color(0xFFE69A24),
              ),
            ),
          ),

          // Product card.
          Positioned(
            bottom: 35,
            left: 7,
            child: _FloatingWidget(
              controller: _floatController,
              amplitude: 6,
              reverse: true,
              child: const _MiniInfoCard(
                icon: Icons.eco_rounded,
                title: 'Farm Products',
                subtitle: 'Fresh produce',
                color: Color(0xFF23834A),
              ),
            ),
          ),

          // Trade connection badge.
          Positioned(
            bottom: 38,
            right: 7,
            child: _FloatingWidget(
              controller: _floatController,
              amplitude: 10,
              child: const _MiniInfoCard(
                icon: Icons.handshake_rounded,
                title: 'Trade',
                subtitle: 'Connect & grow',
                color: Color(0xFF8B65B5),
              ),
            ),
          ),

          // Small floating decoration.
          Positioned(
            top: 5,
            child: _AnimatedBadge(
              controller: _pulseController,
              icon: Icons.storefront_rounded,
              color: const Color(0xFF23834A),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------
  // PAGE 3: AGRICULTURAL SUPPLIERS
  // -------------------------------------------------------

  Widget _buildSupplierIllustration() {
    return SizedBox(
      height: 320,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _illustrationCircle(size: 270, color: const Color(0xFFFFF0D8)),

          // Main supplier panel.
          Positioned(
            top: 43,
            child: Container(
              width: 225,
              height: 224,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.86),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFE69A24).withValues(alpha: 0.12),
                    blurRadius: 25,
                  ),
                ],
              ),
            ),
          ),

          // Central input package.
          Positioned(
            bottom: 54,
            child: _FloatingWidget(
              controller: _floatController,
              amplitude: 8,
              child: Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFC45E), Color(0xFFE69A24)],
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFE69A24).withValues(alpha: 0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.inventory_2_rounded,
                  size: 61,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          Positioned(
            top: 48,
            left: 15,
            child: _FloatingWidget(
              controller: _floatController,
              amplitude: 9,
              child: const _MiniInfoCard(
                icon: Icons.grass_rounded,
                title: 'Seeds',
                subtitle: 'Quality seeds',
                color: Color(0xFF23834A),
              ),
            ),
          ),

          Positioned(
            top: 48,
            right: 15,
            child: _FloatingWidget(
              controller: _floatController,
              amplitude: 7,
              reverse: true,
              child: const _MiniInfoCard(
                icon: Icons.science_rounded,
                title: 'Fertilizer',
                subtitle: 'Farm nutrients',
                color: Color(0xFF8B65B5),
              ),
            ),
          ),

          Positioned(
            bottom: 43,
            left: 8,
            child: _FloatingWidget(
              controller: _floatController,
              amplitude: 8,
              reverse: true,
              child: const _MiniInfoCard(
                icon: Icons.handyman_rounded,
                title: 'Equipment',
                subtitle: 'Farm tools',
                color: Color(0xFF2878B5),
              ),
            ),
          ),

          Positioned(
            bottom: 43,
            right: 8,
            child: _FloatingWidget(
              controller: _floatController,
              amplitude: 10,
              child: const _MiniInfoCard(
                icon: Icons.storefront_rounded,
                title: 'Suppliers',
                subtitle: 'Input providers',
                color: Color(0xFFE69A24),
              ),
            ),
          ),

          Positioned(
            top: 5,
            child: _AnimatedBadge(
              controller: _pulseController,
              icon: Icons.inventory_rounded,
              color: const Color(0xFFE69A24),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------
  // PAGE 4: FARMERS, AGENTS AND EXPERTS
  // -------------------------------------------------------

  Widget _buildFarmerSupportIllustration() {
    return SizedBox(
      height: 320,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _illustrationCircle(size: 270, color: const Color(0xFFE8E2F5)),

          // Collaboration panel.
          Positioned(
            top: 35,
            child: Container(
              width: 225,
              height: 235,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF8B65B5).withValues(alpha: 0.12),
                    blurRadius: 25,
                  ),
                ],
              ),
            ),
          ),

          // Central collaboration icon.
          Positioned(
            bottom: 55,
            child: _FloatingWidget(
              controller: _floatController,
              amplitude: 8,
              child: Container(
                width: 115,
                height: 115,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF9875C3), Color(0xFF67479A)],
                  ),
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF8B65B5).withValues(alpha: 0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.groups_rounded,
                  color: Colors.white,
                  size: 65,
                ),
              ),
            ),
          ),

          Positioned(
            top: 43,
            left: 12,
            child: _FloatingWidget(
              controller: _floatController,
              amplitude: 8,
              child: const _MiniInfoCard(
                icon: Icons.agriculture_rounded,
                title: 'Farmers',
                subtitle: 'Share challenges',
                color: Color(0xFF23834A),
              ),
            ),
          ),

          Positioned(
            top: 43,
            right: 12,
            child: _FloatingWidget(
              controller: _floatController,
              amplitude: 10,
              reverse: true,
              child: const _MiniInfoCard(
                icon: Icons.support_agent_rounded,
                title: 'Agents',
                subtitle: 'User assistance',
                color: Color(0xFF238C91),
              ),
            ),
          ),

          Positioned(
            bottom: 42,
            left: 7,
            child: _FloatingWidget(
              controller: _floatController,
              amplitude: 7,
              reverse: true,
              child: const _MiniInfoCard(
                icon: Icons.science_rounded,
                title: 'Experts',
                subtitle: 'Professional advice',
                color: Color(0xFF8B65B5),
              ),
            ),
          ),

          Positioned(
            bottom: 42,
            right: 7,
            child: _FloatingWidget(
              controller: _floatController,
              amplitude: 9,
              child: const _MiniInfoCard(
                icon: Icons.lightbulb_rounded,
                title: 'Knowledge',
                subtitle: 'Learn & improve',
                color: Color(0xFFE69A24),
              ),
            ),
          ),

          Positioned(
            top: 5,
            child: _AnimatedBadge(
              controller: _pulseController,
              icon: Icons.handshake_rounded,
              color: const Color(0xFF8B65B5),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------
  // REUSABLE ILLUSTRATION COMPONENTS
  // -------------------------------------------------------

  Widget _illustrationCircle({required double size, required Color color}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.65),
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.8),
          width: 5,
        ),
      ),
    );
  }

  Widget _buildServiceHighlights() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                color: Color(0xFFE69A24),
                size: 19,
              ),
              SizedBox(width: 7),
              Text(
                'Explore the AgroLink ecosystem',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _services.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 9,
              crossAxisSpacing: 9,
              childAspectRatio: 2.5,
            ),
            itemBuilder: (context, index) {
              return _AnimatedServiceCard(
                service: _services[index],
                index: index,
                onTap: _openLogin,
              );
            },
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------
  // BOTTOM CONTROLS
  // -------------------------------------------------------

  Widget _buildBottomControls() {
    final isLastPage = _currentPage == _pages.length - 1;

    return Padding(
      padding: const EdgeInsets.fromLTRB(23, 8, 23, 17),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _pages.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _currentPage == index ? 27 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _currentPage == index
                      ? AppColors.primary
                      : Colors.black12,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            height: 53,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF176A3A), Color(0xFF36A65D)],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.24),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _continue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isLastPage ? 'Get Started' : 'Continue',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Connecting Ethiopia’s agricultural community',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// =======================================================
// REUSABLE ANIMATED WIDGETS
// =======================================================

class _FloatingWidget extends StatelessWidget {
  final AnimationController controller;
  final Widget child;
  final double amplitude;
  final bool reverse;

  const _FloatingWidget({
    required this.controller,
    required this.child,
    this.amplitude = 7,
    this.reverse = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (context, child) {
        final direction = reverse ? -1.0 : 1.0;

        return Transform.translate(
          offset: Offset(
            0,
            math.sin(controller.value * math.pi) * amplitude * direction,
          ),
          child: child,
        );
      },
    );
  }
}

class _AnimatedBadge extends StatelessWidget {
  final AnimationController controller;
  final IconData icon;
  final Color color;

  const _AnimatedBadge({
    required this.controller,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Transform.scale(
          scale: 1 + controller.value * 0.12,
          child: child,
        );
      },
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.25), blurRadius: 15),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }
}

class _MiniInfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _MiniInfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 31,
            height: 31,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 8,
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

class _AnimatedServiceCard extends StatefulWidget {
  final _ServiceHighlight service;
  final int index;
  final VoidCallback onTap;

  const _AnimatedServiceCard({
    required this.service,
    required this.index,
    required this.onTap,
  });

  @override
  State<_AnimatedServiceCard> createState() => _AnimatedServiceCardState();
}

class _AnimatedServiceCardState extends State<_AnimatedServiceCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1300 + widget.index * 150),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, -2 * _controller.value),
          child: child,
        );
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
            decoration: BoxDecoration(
              color: service.background,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: service.color.withValues(alpha: 0.17)),
            ),
            child: Row(
              children: [
                Container(
                  width: 35,
                  height: 35,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(service.icon, color: service.color, size: 20),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: service.color,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        service.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 9,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =======================================================
// MODELS
// =======================================================

class _OnboardingContent {
  final String title;
  final String description;
  final String label;

  const _OnboardingContent({
    required this.title,
    required this.description,
    required this.label,
  });
}

class _Stakeholder {
  final String label;
  final IconData icon;
  final Color color;

  const _Stakeholder(this.label, this.icon, this.color);
}

class _ServiceHighlight {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color background;

  const _ServiceHighlight({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.background,
  });
}

class _BackgroundCircle extends StatelessWidget {
  final double size;
  final Color color;

  const _BackgroundCircle({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

// =======================================================
// CUSTOM PAINTERS
// =======================================================

class _ConnectionPainter extends CustomPainter {
  final Offset center;
  final double radius;
  final int count;

  const _ConnectionPainter({
    required this.center,
    required this.radius,
    required this.count,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.16)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final orbitPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.2)
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, radius, orbitPaint);

    for (int i = 0; i < count; i++) {
      final angle = -math.pi / 2 + i * 2 * math.pi / count;

      final point = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );

      canvas.drawLine(center, point, linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ConnectionPainter oldDelegate) {
    return oldDelegate.center != center ||
        oldDelegate.radius != radius ||
        oldDelegate.count != count;
  }
}

class _OrbitDotsPainter extends CustomPainter {
  final Offset center;
  final double radius;
  final double rotation;

  const _OrbitDotsPainter({
    required this.center,
    required this.radius,
    required this.rotation,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < 8; i++) {
      final angle = rotation + i * 2 * math.pi / 8;

      final point = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );

      final paint = Paint()
        ..color = i.isEven ? const Color(0xFF23834A) : const Color(0xFFE69A24);

      canvas.drawCircle(point, 4, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _OrbitDotsPainter oldDelegate) {
    return oldDelegate.rotation != rotation;
  }
}
