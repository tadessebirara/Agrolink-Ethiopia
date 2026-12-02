import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/features/agent/theme/agent_colors.dart';
import 'package:mobile_app/features/authentication/data/auth_provider.dart';
import 'package:mobile_app/features/agent/farmers/models/agent_farmer.dart';
import '../providers/agent_farmer_provider.dart';
import 'register_farmer_page.dart';
import 'agent_farmer_profile_page.dart';
import 'assist_listing_page.dart';
import 'agent_market_request_page.dart';
import 'package:mobile_app/features/provider/expert/presentation/pages/experts_page.dart';
import 'package:mobile_app/features/provider/supplier/presentation/pages/suppliers_page.dart';

class AgentFarmersPage extends ConsumerStatefulWidget {
  final String initialQuery;
  final bool onlyNeedsFollowUp;

  const AgentFarmersPage({
    super.key,
    this.initialQuery = '',
    this.onlyNeedsFollowUp = false,
  });

  @override
  ConsumerState<AgentFarmersPage> createState() => _AgentFarmersPageState();
}

class _AgentFarmersPageState extends ConsumerState<AgentFarmersPage> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery.trim();
    _searchController.text = _query;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final agent = ref.read(currentUserProvider);
      if (agent != null && agent.role.isAgent) {
        ref.read(agentFarmersProvider.notifier).loadAssigned(agent.id);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _registerFarmer() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const RegisterFarmerPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final agent = ref.watch(currentUserProvider);
    final state = ref.watch(agentFarmersProvider);
    final farmers = state.farmers.where((farmer) {
      final query = _query.toLowerCase();
      final matchesSearch =
          query.isEmpty ||
          farmer.fullName.toLowerCase().contains(query) ||
          farmer.phoneNumber.toLowerCase().contains(query) ||
          farmer.location.toLowerCase().contains(query) ||
          farmer.farmName.toLowerCase().contains(query) ||
          farmer.crops.any((crop) => crop.toLowerCase().contains(query)) ||
          farmer.livestock.any(
            (animal) => animal.toLowerCase().contains(query),
          );
      final matchesFollowUp =
          !widget.onlyNeedsFollowUp || farmer.supportStatus != 'Active';
      return matchesSearch && matchesFollowUp;
    }).toList();

    if (agent == null || !agent.role.isAgent) {
      return const Center(child: Text('Sign in with an agent demo account.'));
    }

    return Scaffold(
      backgroundColor: AgentColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.onlyNeedsFollowUp
                                  ? 'Follow-up needed'
                                  : 'My farmers',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.onlyNeedsFollowUp
                                  ? 'Farmers whose support status needs attention.'
                                  : 'Assigned to ${agent.fullName}.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton.filled(
                        tooltip: 'Register farmer',
                        onPressed: _registerFarmer,
                        icon: const Icon(Icons.person_add_alt_1_outlined),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value.trim()),
                    decoration: InputDecoration(
                      hintText: 'Search assigned farmers',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _CountPill(
                        label: 'Assigned',
                        count: state.farmers.length,
                      ),
                      const SizedBox(width: 8),
                      _CountPill(
                        label: 'Follow-up',
                        count: state.farmers
                            .where((farmer) => farmer.supportStatus != 'Active')
                            .length,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: state.isLoading && state.farmers.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : state.error != null && state.farmers.isEmpty
                  ? Center(
                      child: Text('Could not load farmers: ${state.error}'),
                    )
                  : farmers.isEmpty
                  ? _EmptyFarmers(
                      hasSearch: _query.isNotEmpty || widget.onlyNeedsFollowUp,
                      onlyFollowUp: widget.onlyNeedsFollowUp,
                      onRegister: _registerFarmer,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      itemCount: farmers.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) => _FarmerCard(
                        farmer: farmers[index],
                        onTap: () => _showDetails(farmers[index]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetails(AgentFarmer farmer) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                farmer.fullName,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              _DetailRow(
                label: 'Farm',
                value: farmer.farmName.isEmpty
                    ? 'Not provided'
                    : farmer.farmName,
              ),
              _DetailRow(label: 'Location', value: farmer.location),
              _DetailRow(label: 'Phone', value: farmer.phoneNumber),
              if (farmer.farmSizeHectares.isNotEmpty)
                _DetailRow(
                  label: 'Farm size',
                  value: '${farmer.farmSizeHectares} hectares',
                ),
              _DetailRow(
                label: 'Crops',
                value: farmer.crops.isEmpty
                    ? 'Not recorded'
                    : farmer.crops.join(', '),
              ),
              _DetailRow(
                label: 'Livestock',
                value: farmer.livestock.isEmpty
                    ? 'Not recorded'
                    : farmer.livestock.join(', '),
              ),
              _DetailRow(label: 'Support', value: farmer.supportStatus),
              _DetailRow(
                label: 'Consent recorded',
                value: MaterialLocalizations.of(
                  context,
                ).formatMediumDate(farmer.consentRecordedAt),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _openFarmerPage(AgentFarmerProfilePage(farmer: farmer));
                      },
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit profile'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _openFarmerPage(
                          AssistListingPage(initialFarmerId: farmer.id),
                        );
                      },
                      icon: const Icon(Icons.add_business_outlined),
                      label: const Text('List produce'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  ActionChip(
                    avatar: const Icon(
                      Icons.shopping_basket_outlined,
                      size: 18,
                    ),
                    label: const Text('Find products'),
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      _openFarmerPage(
                        AgentMarketRequestPage(initialFarmerId: farmer.id),
                      );
                    },
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.support_agent_outlined, size: 18),
                    label: const Text('Ask an expert'),
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      _openFarmerPage(ExpertsPage(assistedFarmer: farmer));
                    },
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.storefront_outlined, size: 18),
                    label: const Text('Find suppliers'),
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      _openFarmerPage(const SuppliersPage());
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openFarmerPage(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }
}

class _FarmerCard extends StatelessWidget {
  final AgentFarmer farmer;
  final VoidCallback onTap;

  const _FarmerCard({required this.farmer, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final needsFollowUp = farmer.supportStatus != 'Active';
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: AgentColors.mint,
          foregroundColor: AppColors.primary,
          child: Text(_initials(farmer.fullName)),
        ),
        title: Text(
          farmer.fullName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text('${farmer.farmName} · ${farmer.location}', maxLines: 2),
        trailing: Icon(
          needsFollowUp
              ? Icons.notifications_active_outlined
              : Icons.chevron_right,
          color: needsFollowUp ? AppColors.warning : AppColors.textSecondary,
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    return parts
        .take(2)
        .map((part) => part.isEmpty ? '' : part[0])
        .join()
        .toUpperCase();
  }
}

class _CountPill extends StatelessWidget {
  final String label;
  final int count;

  const _CountPill({required this.label, required this.count});

  @override
  Widget build(BuildContext context) => Chip(
    label: Text('$label · $count'),
    side: BorderSide.none,
    backgroundColor: AgentColors.mint,
  );
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 125,
          child: Text(
            label,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

class _EmptyFarmers extends StatelessWidget {
  final bool hasSearch;
  final bool onlyFollowUp;
  final VoidCallback onRegister;

  const _EmptyFarmers({
    required this.hasSearch,
    required this.onlyFollowUp,
    required this.onRegister,
  });

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            hasSearch ? Icons.search_off_rounded : Icons.people_outline,
            size: 44,
            color: AppColors.primary,
          ),
          const SizedBox(height: 12),
          Text(
            onlyFollowUp
                ? 'No farmers need follow-up'
                : hasSearch
                ? 'No assigned farmers match that search.'
                : 'No farmers are assigned yet.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (onlyFollowUp) ...[
            const SizedBox(height: 8),
            const Text(
              'All assigned farmers are up to date.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, height: 1.5),
            ),
          ] else if (!hasSearch) ...[
            const SizedBox(height: 8),
            const Text(
              'Register a farmer with their permission to begin supporting them.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, height: 1.5),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRegister,
              icon: const Icon(Icons.person_add_alt_1_outlined),
              label: const Text('Register farmer'),
            ),
          ],
        ],
      ),
    ),
  );
}
