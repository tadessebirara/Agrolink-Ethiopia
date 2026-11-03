import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../data/demo_expert_questions.dart';
import '../../models/agricultural_expert.dart';
import '../../models/expert_question.dart';

class ExpertQuestionPage extends StatefulWidget {
  final Expert expert;

  const ExpertQuestionPage({super.key, required this.expert});

  @override
  State<ExpertQuestionPage> createState() => _ExpertQuestionPageState();
}

class _ExpertQuestionPageState extends State<ExpertQuestionPage> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedIssueType = 'Crop Production';
  bool _isLoading = false;

  final List<String> _issueTypes = [
    'Crop Production',
    'Plant Disease',
    'Pest Problem',
    'Soil Problem',
    'Animal Health',
    'Irrigation',
    'Other',
  ];

  @override
  void dispose() {
    _subjectController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitQuestion() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    final question = ExpertQuestion(
      id: 'question-${DateTime.now().microsecondsSinceEpoch}',
      farmerId: 'farmer-001',
      expertId: widget.expert.id,
      expertName: widget.expert.fullName,
      subject: _subjectController.text.trim(),
      description: _descriptionController.text.trim(),
      issueType: _selectedIssueType,
      status: ExpertQuestionStatus.pending,
      createdAt: DateTime.now(),
    );

    DemoExpertQuestions.questions.insert(0, question);

    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Your question has been submitted (demo mode).',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Ask an Expert'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildExpertInformation(),
                const SizedBox(height: 28),
                const Text(
                  'Describe Your Agricultural Problem',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Provide clear information so the expert can better understand your problem.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                _buildIssueTypeField(),
                const SizedBox(height: 20),
                _buildSubjectField(),
                const SizedBox(height: 20),
                _buildDescriptionField(),
                const SizedBox(height: 28),
                PrimaryButton(
                  label: 'Submit Question',
                  icon: Icons.send_outlined,
                  isExpanded: true,
                  isLoading: _isLoading,
                  onPressed: _isLoading ? null : _submitQuestion,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Note: This demo does not send your question to a real expert yet.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExpertInformation() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.surface,
            child: Icon(Icons.person_outline, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.expert.fullName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.expert.professionalTitle,
                  style: const TextStyle(
                    fontSize: 12,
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

  Widget _buildIssueTypeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Problem Category'),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _selectedIssueType,
          decoration: _inputDecoration(hint: 'Select problem category'),
          items: _issueTypes.map((type) {
            return DropdownMenuItem(value: type, child: Text(type));
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _selectedIssueType = value;
              });
            }
          },
        ),
      ],
    );
  }

  Widget _buildSubjectField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Question Subject'),
        const SizedBox(height: 8),
        TextFormField(
          controller: _subjectController,
          decoration: _inputDecoration(
            hint: 'Example: Yellow leaves on my maize plants',
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter your question subject.';
            }

            if (value.trim().length < 5) {
              return 'Subject must contain at least 5 characters.';
            }

            return null;
          },
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Problem Description'),
        const SizedBox(height: 8),
        TextFormField(
          controller: _descriptionController,
          minLines: 5,
          maxLines: 8,
          decoration: _inputDecoration(
            hint:
                'Describe what happened, when it started, and what you have observed...',
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please describe your agricultural problem.';
            }

            if (value.trim().length < 20) {
              return 'Please provide at least 20 characters.';
            }

            return null;
          },
        ),
      ],
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }

  InputDecoration _inputDecoration({required String hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.all(14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }
}
