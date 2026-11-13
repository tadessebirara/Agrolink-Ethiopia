import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../authentication/presentation/pages/agent_login_page.dart';

class AgentSplashScreen extends StatefulWidget {
  const AgentSplashScreen({super.key});

  @override
  State<AgentSplashScreen> createState() => _AgentSplashScreenState();
}

class _AgentSplashScreenState extends State<AgentSplashScreen>
    with TickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _pulseController;
  late final AnimationController _orbitController;
  late final AnimationController _floatController;
  late final AnimationController _backgroundController;

  int _currentPage = 0;

  final List<_AgentOnboardingContent> _pages = const [
    _AgentOnboardingContent(
      title: 'Be the Bridge Between Farmers and Opportunities',
      description:
          'As an AgroLink Agent, help farmers access digital agricultural '
          'services, even when they have limited access to technology.',
      label: 'YOUR ROLE IN THE AGROLINK ECOSYSTEM',
      icon: Icons.handshake_rounded,
      color: Color(0xFF23834A),
    ),
    _AgentOnboardingContent(
      title: 'Bring Every Farmer Closer to Support',
      description:
          'Assist farmers in registering, accessing services and sharing '
          'their agricultural needs through one connected platform.',
      label: 'FARMER ASSISTANCE',
      icon: Icons.agriculture_rounded,
      color: Color(0xFF2878B5),
    ),
    _AgentOnboardingContent(
      title: 'Connect Farmers with Trusted Experts',
      description:
          'Help farmers report challenges and connect with agricultural '
          'professionals for practical knowledge and guidance.',
      label: 'EXPERT CONNECTION',
      icon: Icons.support_agent_rounded,
      color: Color(0xFF8B65B5),
    ),
    _AgentOnboardingContent(
      title: 'Turn Local Challenges into Progress',
      description:
          'Follow up on farmer needs, connect them with suppliers and '
          'support stronger agricultural communities.',
      label: 'IMPACT & COLLABORATION',
      icon: Icons.trending_up_rounded,
      color: Color(0xFFE69A24),
    ),
  ];

  final List<_AgentStakeholder> _stakeholders = const [
    _AgentStakeholder('Farmers', Icons.agriculture_rounded, Color(0xFF23834A)),
    _AgentStakeholder('Agents', Icons.support_agent_rounded, Color(0xFF238C91)),
    _AgentStakeholder('Experts', Icons.science_rounded, Color(0xFF8B65B5)),
    _AgentStakeholder('Suppliers', Icons.storefront_rounded, Color(0xFFE69A24)),
    _AgentStakeholder('Knowledge', Icons.menu_book_rounded, Color(0xFF2878B5)),
    _AgentStakeholder('Community', Icons.groups_rounded, Color(0xFF497AAB)),
    _AgentStakeholder(
      'Support',
      Icons.volunteer_activism_rounded,
      Color(0xFFB87942),
    ),
    _AgentStakeholder('Growth', Icons.eco_rounded, Color(0xFF639B55)),
  ];

  final List<_AgentService> _services = const [
    _AgentService(
      title: 'My Farmers',
      subtitle: 'Assist & manage',
      icon: Icons.people_alt_rounded,
      color: Color(0xFF23834A),
      background: Color(0xFFE7F5E9),
    ),
    _AgentService(
      title: 'Issue Reporting',
      subtitle: 'Record challenges',
      icon: Icons.assignment_rounded,
      color: Color(0xFF2878B5),
      background: Color(0xFFE7F1FB),
    ),
    _AgentService(
      title: 'Expert Support',
      subtitle: 'Connect & guide',
      icon: Icons.support_agent_rounded,
      color: Color(0xFF8B65B5),
      background: Color(0xFFF1EAF9),
    ),
    _AgentService(
      title: 'Suppliers',
      subtitle: 'Find farm inputs',
      icon: Icons.storefront_rounded,
      color: Color(0xFFE69A24),
      background: Color(0xFFFFF3DE),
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

  // Every interactive onboarding item opens Agent login.
  void _openLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const AgentLoginPage()),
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
  // ANIMATED BACKGROUND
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
                    Color(0xFFF2FFF3),
                    Color(0xFFFFFCF0),
                    Color(0xFFEAF7EF),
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
            child: const Icon(
              Icons.support_agent_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 10),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AgroLink Agent',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryDark,
                ),
              ),
              Text(
                'FARMER SUPPORT NETWORK',
                style: TextStyle(
                  fontSize: 8,
                  letterSpacing: 1.5,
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
  // PAGE ILLUSTRATIONS
  // -------------------------------------------------------

  Widget _buildIllustration(int index) {
    switch (index) {
      case 0:
        return _buildAgentEcosystem();
      case 1:
        return _buildFarmerAssistance();
      case 2:
        return _buildExpertConnection();
      case 3:
        return _buildCommunityImpact();
      default:
        return _buildAgentEcosystem();
    }
  }

  // PAGE 1: AGENT AT THE CENTER OF THE ECOSYSTEM

  Widget _buildAgentEcosystem() {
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
            colors: [Color(0xFF176A3A), Color(0xFF65B96E)],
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
            Icon(Icons.support_agent_rounded, size: 39, color: Colors.white),
            SizedBox(height: 4),
            Text(
              'AGROLINK',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
                color: Colors.white,
              ),
            ),
            Text(
              'AGENT',
              style: TextStyle(
                fontSize: 9,
                letterSpacing: 2.5,
                fontWeight: FontWeight.w800,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStakeholder(
    _AgentStakeholder stakeholder,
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

  // PAGE 2: ASSISTING FARMERS

  Widget _buildFarmerAssistance() {
    return _buildIllustrationPanel(
      background: const Color(0xFFDCEFE4),
      centerIcon: Icons.agriculture_rounded,
      centerColor: const Color(0xFF23834A),
      cards: const [
        _MiniCardData(
          icon: Icons.person_add_alt_1_rounded,
          title: 'Registration',
          subtitle: 'Assist farmers',
          color: Color(0xFF23834A),
          left: true,
          top: true,
        ),
        _MiniCardData(
          icon: Icons.phone_android_rounded,
          title: 'Digital Access',
          subtitle: 'Help users',
          color: Color(0xFF2878B5),
          left: false,
          top: true,
        ),
        _MiniCardData(
          icon: Icons.assignment_rounded,
          title: 'Farmer Issues',
          subtitle: 'Record needs',
          color: Color(0xFFE69A24),
          left: true,
          top: false,
        ),
        _MiniCardData(
          icon: Icons.people_alt_rounded,
          title: 'My Farmers',
          subtitle: 'Follow up',
          color: Color(0xFF8B65B5),
          left: false,
          top: false,
        ),
      ],
    );
  }

  // PAGE 3: EXPERTS AND AGRICULTURAL KNOWLEDGE

  Widget _buildExpertConnection() {
    return _buildIllustrationPanel(
      background: const Color(0xFFE8E2F5),
      centerIcon: Icons.support_agent_rounded,
      centerColor: const Color(0xFF8057A5),
      cards: const [
        _MiniCardData(
          icon: Icons.agriculture_rounded,
          title: 'Farmers',
          subtitle: 'Need guidance',
          color: Color(0xFF23834A),
          left: true,
          top: true,
        ),
        _MiniCardData(
          icon: Icons.support_agent_rounded,
          title: 'Agent',
          subtitle: 'Connect people',
          color: Color(0xFF238C91),
          left: false,
          top: true,
        ),
        _MiniCardData(
          icon: Icons.science_rounded,
          title: 'Experts',
          subtitle: 'Share knowledge',
          color: Color(0xFF8B65B5),
          left: true,
          top: false,
        ),
        _MiniCardData(
          icon: Icons.lightbulb_rounded,
          title: 'Solutions',
          subtitle: 'Practical advice',
          color: Color(0xFFE69A24),
          left: false,
          top: false,
        ),
      ],
    );
  }

  // PAGE 4: COMMUNITY IMPACT

  Widget _buildCommunityImpact() {
    return _buildIllustrationPanel(
      background: const Color(0xFFFFF0D8),
      centerIcon: Icons.groups_rounded,
      centerColor: const Color(0xFFE69A24),
      cards: const [
        _MiniCardData(
          icon: Icons.storefront_rounded,
          title: 'Suppliers',
          subtitle: 'Farm inputs',
          color: Color(0xFFE69A24),
          left: true,
          top: true,
        ),
        _MiniCardData(
          icon: Icons.assignment_turned_in_rounded,
          title: 'Follow-ups',
          subtitle: 'Track progress',
          color: Color(0xFF2878B5),
          left: false,
          top: true,
        ),
        _MiniCardData(
          icon: Icons.eco_rounded,
          title: 'Growth',
          subtitle: 'Better farming',
          color: Color(0xFF23834A),
          left: true,
          top: false,
        ),
        _MiniCardData(
          icon: Icons.handshake_rounded,
          title: 'Community',
          subtitle: 'Work together',
          color: Color(0xFF8B65B5),
          left: false,
          top: false,
        ),
      ],
    );
  }

  // Shared illustration layout for pages 2, 3 and 4.

  Widget _buildIllustrationPanel({
    required Color background,
    required IconData centerIcon,
    required Color centerColor,
    required List<_MiniCardData> cards,
  }) {
    return SizedBox(
      height: 320,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _illustrationCircle(size: 270, color: background),
          Positioned(
            top: 42,
            child: Container(
              width: 225,
              height: 225,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: centerColor.withValues(alpha: 0.10),
                    blurRadius: 20,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 79,
            child: _FloatingWidget(
              controller: _floatController,
              amplitude: 8,
              child: Container(
                width: 105,
                height: 105,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [centerColor.withValues(alpha: 0.78), centerColor],
                  ),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: centerColor.withValues(alpha: 0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(centerIcon, color: Colors.white, size: 60),
              ),
            ),
          ),
          for (final card in cards)
            Positioned(
              top: card.top ? 46 : null,
              bottom: card.top ? null : 43,
              left: card.left ? 8 : null,
              right: card.left ? null : 8,
              child: _FloatingWidget(
                controller: _floatController,
                amplitude: card.left ? 8 : 10,
                reverse: !card.left,
                child: _MiniInfoCard(
                  icon: card.icon,
                  title: card.title,
                  subtitle: card.subtitle,
                  color: card.color,
                ),
              ),
            ),
          Positioned(
            top: 5,
            child: _AnimatedBadge(
              controller: _pulseController,
              icon: Icons.handshake_rounded,
              color: centerColor,
            ),
          ),
        ],
      ),
    );
  }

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

  // -------------------------------------------------------
  // SERVICE HIGHLIGHTS
  // -------------------------------------------------------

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
                'Your Agent workspace',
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
            'Supporting farmers. Strengthening communities.',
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
  final _AgentService service;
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
// DATA MODELS
// =======================================================

class _AgentOnboardingContent {
  final String title;
  final String description;
  final String label;
  final IconData icon;
  final Color color;

  const _AgentOnboardingContent({
    required this.title,
    required this.description,
    required this.label,
    required this.icon,
    required this.color,
  });
}

class _AgentStakeholder {
  final String label;
  final IconData icon;
  final Color color;

  const _AgentStakeholder(this.label, this.icon, this.color);
}

class _AgentService {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color background;

  const _AgentService({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.background,
  });
}

class _MiniCardData {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool left;
  final bool top;

  const _MiniCardData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.left,
    required this.top,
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
