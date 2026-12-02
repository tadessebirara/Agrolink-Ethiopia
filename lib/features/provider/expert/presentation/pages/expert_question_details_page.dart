import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/features/agent/theme/agent_colors.dart';
import 'package:mobile_app/features/authentication/data/auth_provider.dart';
import '../../models/expert_question.dart';
import 'package:mobile_app/features/provider/expert/presentation/providers/expert_question_provider.dart';

class ExpertQuestionDetailsPage extends ConsumerStatefulWidget {
  final ExpertQuestion question;

  const ExpertQuestionDetailsPage({super.key, required this.question});

  @override
  ConsumerState<ExpertQuestionDetailsPage> createState() =>
      _ExpertQuestionDetailsPageState();
}

class _ExpertQuestionDetailsPageState
    extends ConsumerState<ExpertQuestionDetailsPage> {
  late ExpertQuestion _question;
  final _responseController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _question = widget.question;
  }

  @override
  void dispose() {
    _responseController.dispose();
    super.dispose();
  }

  void _submitResponse() {
    final response = _responseController.text.trim();
    if (response.isEmpty) return;

    final updated = _question.copyWith(
      expertResponse: response,
      status: ExpertQuestionStatus.answered,
      answeredAt: DateTime.now(),
    );
    ref.read(expertQuestionsProvider.notifier).update(updated);
    setState(() => _question = updated);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Demo answer saved.')));
  }

  Color get _statusColor {
    switch (_question.status) {
      case ExpertQuestionStatus.pending:
        return AppColors.warning;
      case ExpertQuestionStatus.inProgress:
        return AppColors.info;
      case ExpertQuestionStatus.answered:
        return AppColors.success;
      case ExpertQuestionStatus.closed:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final canAnswer =
        user?.role.isExpert == true &&
        user?.id == _question.expertId &&
        (_question.status == ExpertQuestionStatus.pending ||
            _question.status == ExpertQuestionStatus.inProgress);
    return Scaffold(
      backgroundColor: _question.assistedByAgentId == null
          ? AppColors.background
          : AgentColors.background,
      appBar: AppBar(
        title: const Text('Question Details'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatus(),
            const SizedBox(height: 20),
            _buildQuestionInformation(),
            const SizedBox(height: 24),
            _buildDescription(),
            const SizedBox(height: 24),
            _buildExpertInformation(),
            if (_question.expertResponse != null) ...[
              const SizedBox(height: 24),
              _buildExpertResponse(),
            ],
            if (canAnswer) ...[
              const SizedBox(height: 24),
              Text(
                'Write an answer',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _responseController,
                minLines: 3,
                maxLines: 6,
                decoration: const InputDecoration(
                  hintText: 'Share clear, practical guidance...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _submitResponse,
                  icon: const Icon(Icons.send_outlined),
                  label: const Text('Save demo answer'),
                ),
              ),
            ],
            const SizedBox(height: 24),
            _buildSubmissionDate(),
            if (_question.answeredAt != null) ...[
              const SizedBox(height: 12),
              _buildAnsweredDate(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatus() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _statusColor.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _statusColor.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: _statusColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Status: ${_question.status.label}',
              style: TextStyle(
                color: _statusColor,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionInformation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _question.subject,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            _question.issueType,
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDescription() {
    return _buildSection(
      title: 'Problem Description',
      child: Text(
        _question.description,
        style: const TextStyle(
          fontSize: 14,
          height: 1.6,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildExpertInformation() {
    return _buildSection(
      title: 'Assigned Expert',
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: AppColors.primaryLight,
            child: Icon(Icons.person_outline, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _question.expertName,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpertResponse() {
    return _buildSection(
      title: 'Expert Response',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _question.expertResponse!,
            style: const TextStyle(
              fontSize: 14,
              height: 1.6,
              color: AppColors.textSecondary,
            ),
          ),
          if (_question.answeredAt != null) ...[
            const SizedBox(height: 12),
            Text(
              'Answered on: ${_formatDate(_question.answeredAt!)}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSubmissionDate() {
    return _buildDateRow(
      icon: Icons.calendar_today_outlined,
      label: 'Submitted on',
      date: _question.createdAt,
    );
  }

  Widget _buildAnsweredDate() {
    return _buildDateRow(
      icon: Icons.check_circle_outline,
      label: 'Answered on',
      date: _question.answeredAt!,
    );
  }

  Widget _buildDateRow({
    required IconData icon,
    required String label,
    required DateTime date,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 10),
        Text(
          '$label: ${_formatDate(date)}',
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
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
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }
}
