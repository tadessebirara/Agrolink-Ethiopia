import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/features/agent/farmers/models/agent_farmer.dart';
import 'package:mobile_app/features/agent/farmers/presentation/pages/agent_farmers_page.dart';
import 'package:mobile_app/features/agent/farmers/presentation/pages/agent_market_request_page.dart';
import 'package:mobile_app/features/agent/farmers/presentation/pages/assist_listing_page.dart';
import 'package:mobile_app/features/agent/farmers/presentation/pages/register_farmer_page.dart';
import 'package:mobile_app/features/agent/farmers/presentation/providers/agent_farmer_provider.dart';
import 'package:mobile_app/features/authentication/data/auth_provider.dart';
import 'package:mobile_app/features/chat/presentation/pages/messages_page.dart';
import 'package:mobile_app/features/marketplace/presentation/pages/marketplace_orders_page.dart';
import 'package:mobile_app/features/provider/expert/presentation/pages/experts_page.dart';
import 'package:mobile_app/features/provider/expert/presentation/pages/my_consultations_page.dart';
import 'package:mobile_app/features/provider/expert/presentation/pages/my_expert_questions_page.dart';
import 'package:mobile_app/features/provider/supplier/presentation/pages/suppliers_page.dart';
import 'package:mobile_app/features/agent/theme/agent_colors.dart';
import '../widgets/agent_dashboard_cards.dart';

class AgentHomePage extends ConsumerStatefulWidget {
  const AgentHomePage({super.key});

  @override
  ConsumerState<AgentHomePage> createState() => _AgentHomePageState();
}

class _AgentHomePageState extends ConsumerState<AgentHomePage> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final agent = ref.read(currentUserProvider);
      if (agent?.role.isAgent ?? false) {
        ref.read(agentFarmersProvider.notifier).loadAssigned(agent!.id);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final state = ref.watch(agentFarmersProvider);
    final followUpCount = state.farmers
        .where((farmer) => farmer.supportStatus != 'Active')
        .length;
    final firstName = user?.fullName.trim().split(' ').first ?? 'Agent';
    final screenWidth = MediaQuery.sizeOf(context).width;
    final compactTasks = screenWidth < 400;
    final taskColumns = screenWidth >= 700
        ? 3
        : compactTasks
        ? 1
        : 2;

    return Scaffold(
      backgroundColor: AgentColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AgentColors.heroStart, AgentColors.heroEnd],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22265E3B),
                    blurRadius: 16,
                    offset: Offset(0, 7),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'FIELD SUPPORT',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.78),
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Hello, $firstName',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Support farmers, manage field tasks, and connect them with services.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: _openFarmerSearch,
              decoration: InputDecoration(
                hintText: 'Find an assigned farmer',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: IconButton(
                  tooltip: 'Search farmers',
                  onPressed: () => _openFarmerSearch(_searchController.text),
                  icon: const Icon(Icons.arrow_forward_rounded),
                ),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () => _open(const RegisterFarmerPage()),
              icon: const Icon(Icons.person_add_alt_1_outlined),
              label: const Text('Register a farmer'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 18),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: AgentMetricCard(
                    label: 'Assigned farmers',
                    value: state.isLoading && state.farmers.isEmpty
                        ? '…'
                        : '${state.farmers.length}',
                    icon: Icons.people_alt_outlined,
                    backgroundColor: AgentColors.mint,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AgentMetricCard(
                    label: 'Need follow-up',
                    value: '$followUpCount',
                    icon: Icons.assignment_late_outlined,
                    color: AppColors.warning,
                    backgroundColor: AgentColors.amber,
                    onTap: () =>
                        _open(const AgentFarmersPage(onlyNeedsFollowUp: true)),
                  ),
                ),
              ],
            ),
            if (state.error != null) ...[
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: () {
                  final agent = ref.read(currentUserProvider);
                  if (agent != null) {
                    ref
                        .read(agentFarmersProvider.notifier)
                        .loadAssigned(agent.id);
                  }
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Could not load farmers. Try again'),
              ),
            ],
            const SizedBox(height: 24),
            Text(
              'Support tasks',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: taskColumns,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: compactTasks ? 3.2 : 1.05,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _TaskTile(
                  icon: Icons.people_outline,
                  label: 'Farmer records',
                  subtitle: 'Review and update farm details',
                  tint: AgentColors.mint,
                  accent: AppColors.primary,
                  compact: compactTasks,
                  onTap: () => _open(const AgentFarmersPage()),
                ),
                _TaskTile(
                  icon: Icons.inventory_2_outlined,
                  label: 'List produce',
                  subtitle: 'Publish a farmer’s harvest',
                  tint: AgentColors.teal,
                  accent: const Color(0xFF25847D),
                  compact: compactTasks,
                  onTap: () => _open(const AssistListingPage()),
                ),
                _TaskTile(
                  icon: Icons.shopping_basket_outlined,
                  label: 'Find products',
                  subtitle: 'Request a product for a farmer',
                  tint: AgentColors.amber,
                  accent: const Color(0xFFAD741A),
                  compact: compactTasks,
                  onTap: () => _open(const AgentMarketRequestPage()),
                ),
                _TaskTile(
                  icon: Icons.storefront_outlined,
                  label: 'Find suppliers',
                  subtitle: 'Browse seeds, tools, and supplies',
                  tint: AgentColors.earth,
                  accent: const Color(0xFF9B6840),
                  compact: compactTasks,
                  onTap: () => _open(const SuppliersPage(agentWorkspace: true)),
                ),
                _TaskTile(
                  icon: Icons.support_agent_outlined,
                  label: 'Ask an expert',
                  subtitle: 'Get advice with farmer approval',
                  tint: AgentColors.violet,
                  accent: const Color(0xFF7656A5),
                  compact: compactTasks,
                  onTap: _chooseFarmerForExpert,
                ),
                _TaskTile(
                  icon: Icons.receipt_long_outlined,
                  label: 'Track requests',
                  subtitle: 'Follow up on farmer requests',
                  tint: AgentColors.blue,
                  accent: const Color(0xFF3C6FA4),
                  compact: compactTasks,
                  onTap: () => _open(
                    const MarketplaceOrdersPage(view: OrdersView.agent),
                  ),
                ),
                _TaskTile(
                  icon: Icons.question_answer_outlined,
                  label: 'Farmer questions',
                  subtitle: 'Check replies from experts',
                  tint: AgentColors.teal,
                  accent: const Color(0xFF25847D),
                  compact: compactTasks,
                  onTap: () => _open(
                    MyExpertQuestionsPage(
                      assistedFarmerIds: _assignedFarmerIds,
                    ),
                  ),
                ),
                _TaskTile(
                  icon: Icons.calendar_month_outlined,
                  label: 'Consultations',
                  subtitle: 'Track expert appointments',
                  tint: AgentColors.violet,
                  accent: const Color(0xFF7656A5),
                  compact: compactTasks,
                  onTap: () => _open(
                    MyConsultationsPage(assistedFarmerIds: _assignedFarmerIds),
                  ),
                ),
                _TaskTile(
                  icon: Icons.chat_outlined,
                  label: 'Messages',
                  subtitle: 'Contact your connections',
                  tint: AgentColors.blue,
                  accent: const Color(0xFF3C6FA4),
                  compact: compactTasks,
                  onTap: () => _open(const MessagesPage()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openFarmerSearch(String query) {
    _open(AgentFarmersPage(initialQuery: query));
  }

  Set<String> get _assignedFarmerIds =>
      ref.read(agentFarmersProvider).farmers.map((farmer) => farmer.id).toSet();

  Future<void> _chooseFarmerForExpert() async {
    final farmers = ref.read(agentFarmersProvider).farmers;
    if (farmers.isEmpty) {
      _showMessage('Register a farmer first to request expert help.');
      return;
    }
    final farmer = await showModalBottomSheet<AgentFarmer>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
              child: Text(
                'Who needs advice?',
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
            ),
            for (final farmer in farmers)
              ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.agriculture_outlined),
                ),
                title: Text(farmer.fullName),
                subtitle: Text(farmer.location),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.pop(sheetContext, farmer),
              ),
          ],
        ),
      ),
    );
    if (farmer != null && mounted) {
      _open(ExpertsPage(assistedFarmer: farmer));
    }
  }

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }
}

class _TaskTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color tint;
  final Color accent;
  final bool compact;
  final VoidCallback onTap;

  const _TaskTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.tint,
    required this.accent,
    this.compact = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(compact ? 10 : 14),
        child: compact
            ? Row(
                children: [
                  _icon(),
                  const SizedBox(width: 12),
                  Expanded(child: _labels(context)),
                  const Icon(Icons.chevron_right_rounded, size: 20),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _icon(),
                  const SizedBox(height: 9),
                  _labels(context),
                ],
              ),
      ),
    ),
  );

  Widget _icon() => Container(
    width: 42,
    height: 42,
    decoration: BoxDecoration(
      color: tint,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Icon(icon, color: accent, size: 23),
  );

  Widget _labels(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(
        label,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.titleSmall,
      ),
      const SizedBox(height: 3),
      Text(
        subtitle,
        maxLines: compact ? 1 : 2,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ],
  );
}
