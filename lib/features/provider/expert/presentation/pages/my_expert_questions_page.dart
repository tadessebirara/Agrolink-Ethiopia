import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/features/authentication/data/auth_provider.dart';
import 'package:mobile_app/features/agent/theme/agent_colors.dart';
import '../../models/expert_question.dart';
import 'package:mobile_app/features/provider/expert/presentation/providers/expert_question_provider.dart';
import '../widgets/expert_question_card.dart';
import 'expert_question_details_page.dart';

class MyExpertQuestionsPage extends ConsumerStatefulWidget {
  final Set<String>? assistedFarmerIds;

  const MyExpertQuestionsPage({super.key, this.assistedFarmerIds});

  @override
  ConsumerState<MyExpertQuestionsPage> createState() =>
      _MyExpertQuestionsPageState();
}

class _MyExpertQuestionsPageState extends ConsumerState<MyExpertQuestionsPage> {
  ExpertQuestionStatus? _selectedStatus;
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';

  List<ExpertQuestion> get _farmerQuestions {
    final user = ref.read(currentUserProvider);
    if (user == null) return const [];
    return ref.watch(expertQuestionsProvider).where((question) {
      if (user.role.isExpert) return question.expertId == user.id;
      if (user.role.isAgent && widget.assistedFarmerIds != null) {
        return widget.assistedFarmerIds!.contains(question.farmerId);
      }
      return question.farmerId == user.id;
    }).toList();
  }

  List<ExpertQuestion> get _filteredQuestions {
    return _farmerQuestions.where((question) {
      final matchesStatus =
          _selectedStatus == null || question.status == _selectedStatus;

      final matchesSearch =
          _searchQuery.isEmpty ||
          question.subject.toLowerCase().contains(_searchQuery) ||
          question.expertName.toLowerCase().contains(_searchQuery) ||
          question.issueType.toLowerCase().contains(_searchQuery);

      return matchesStatus && matchesSearch;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final questions = _filteredQuestions;
    final isExpert = ref.watch(currentUserProvider)?.role.isExpert ?? false;
    final isAgent =
        ref.watch(currentUserProvider)?.role.isAgent == true &&
        widget.assistedFarmerIds != null;

    return Scaffold(
      backgroundColor: isAgent ? AgentColors.background : AppColors.background,
      appBar: AppBar(
        title: Text(
          isExpert
              ? 'Question inbox'
              : isAgent
              ? 'Farmer questions'
              : 'My Questions',
        ),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchField(),
            _buildStatusFilters(),
            _buildResultsHeader(questions.length),
            Expanded(
              child: questions.isEmpty
                  ? _buildEmptyState()
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: questions.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final question = questions[index];

                        return ExpertQuestionCard(
                          question: question,
                          onTap: () => _openQuestionDetails(question),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value.trim().toLowerCase();
          });
        },
        decoration: InputDecoration(
          hintText: 'Search your questions...',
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
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusFilters() {
    return SizedBox(
      height: 54,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _buildFilterChip('All', null),
          ...ExpertQuestionStatus.values.map(
            (status) => _buildFilterChip(status.label, status),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, ExpertQuestionStatus? status) {
    final isSelected = _selectedStatus == status;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) {
          setState(() {
            _selectedStatus = status;
          });
        },
        selectedColor: AppColors.primaryLight,
        labelStyle: TextStyle(
          color: isSelected ? AppColors.primaryDark : AppColors.textSecondary,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.border,
        ),
      ),
    );
  }

  Widget _buildResultsHeader(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Submitted Questions',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Text(
            '$count found',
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
            const Icon(
              Icons.question_answer_outlined,
              size: 56,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            const Text(
              'No questions found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your submitted agricultural questions will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openQuestionDetails(ExpertQuestion question) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) => ExpertQuestionDetailsPage(question: question),
      ),
    );
    if (mounted) setState(() {});
  }
}
