import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/features/provider/expert/presentation/providers/expert_provider.dart';
import '../../models/agricultural_expert.dart';
import '../../models/expert_specialization.dart';
import '../widgets/expert_card.dart';
import '../widgets/expert_specialization_card.dart';
import 'expert_details_page.dart';
import 'package:mobile_app/features/agent/farmers/models/agent_farmer.dart';
import 'package:mobile_app/features/agent/theme/agent_colors.dart';

class ExpertsPage extends ConsumerStatefulWidget {
  final AgentFarmer? assistedFarmer;

  const ExpertsPage({super.key, this.assistedFarmer});

  @override
  ConsumerState<ExpertsPage> createState() => _ExpertsPageState();
}

class _ExpertsPageState extends ConsumerState<ExpertsPage> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  ExpertSpecialization? _selectedSpecialization;

  List<Expert> _allExperts = [];

  List<Expert> get _filteredExperts {
    return _allExperts.where((expert) {
      final matchesSearch =
          _searchQuery.isEmpty ||
          expert.fullName.toLowerCase().contains(_searchQuery) ||
          expert.location.toLowerCase().contains(_searchQuery) ||
          expert.professionalTitle.toLowerCase().contains(_searchQuery) ||
          expert.specializations.any(
            (specialization) =>
                specialization.label.toLowerCase().contains(_searchQuery),
          );

      final matchesSpecialization =
          _selectedSpecialization == null ||
          expert.hasSpecialization(_selectedSpecialization!);

      return matchesSearch && matchesSpecialization;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openExpertDetails(Expert expert) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ExpertDetailsPage(
          expert: expert,
          assistedFarmer: widget.assistedFarmer,
        ),
      ),
    );
  }

  void _selectSpecialization(ExpertSpecialization specialization) {
    setState(() {
      _selectedSpecialization = _selectedSpecialization == specialization
          ? null
          : specialization;
    });
  }

  @override
  Widget build(BuildContext context) {
    final expertsState = ref.watch(expertsProvider);
    if (expertsState.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (expertsState.hasError) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Could not load the expert directory.'),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => ref.invalidate(expertsProvider),
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }
    _allExperts = expertsState.asData?.value ?? const [];
    final experts = _filteredExperts;

    return Scaffold(
      backgroundColor: widget.assistedFarmer == null
          ? AppColors.background
          : AgentColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _buildSearchField()),
                  SliverToBoxAdapter(child: _buildSpecializations()),
                  SliverToBoxAdapter(
                    child: _buildResultsHeader(experts.length),
                  ),
                  if (experts.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _buildEmptyState(),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final expert = experts[index];

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: ExpertCard(
                              expert: expert,
                              onTap: () => _openExpertDetails(expert),
                            ),
                          );
                        }, childCount: experts.length),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Agricultural Experts',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Find professional support for your agricultural needs.',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value.trim().toLowerCase();
          });
        },
        decoration: InputDecoration(
          hintText: 'Search experts, skills, or location...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                  icon: const Icon(Icons.close),
                )
              : null,
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border),
          ),
        ),
      ),
    );
  }

  Widget _buildSpecializations() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Browse by Specialization',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 115,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: ExpertSpecialization.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final specialization = ExpertSpecialization.values[index];

                final count = _allExperts
                    .where((expert) => expert.hasSpecialization(specialization))
                    .length;

                return SizedBox(
                  width: 145,
                  child: ExpertSpecializationCard(
                    specialization: specialization,
                    expertCount: count,
                    onTap: () => _selectSpecialization(specialization),
                  ),
                );
              },
            ),
          ),
          if (_selectedSpecialization != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () {
                  setState(() {
                    _selectedSpecialization = null;
                  });
                },
                icon: const Icon(Icons.clear),
                label: const Text('Clear specialization filter'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildResultsHeader(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Available Experts',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Text(
            '$count experts found',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person_search_outlined,
              size: 56,
              color: AppColors.textSecondary.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 16),
            const Text(
              'No experts found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Try another search or specialization.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
