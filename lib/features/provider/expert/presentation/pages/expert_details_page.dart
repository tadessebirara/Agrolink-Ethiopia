import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/core/widgets/primary_button.dart';
import 'package:mobile_app/features/authentication/data/auth_provider.dart';
import '../../models/expert_consultation.dart';
import '../providers/consultation_provider.dart';
import 'ask_expert_page.dart';
import '../../models/agricultural_expert.dart';
import '../../models/expert_specialization.dart';
import 'package:mobile_app/features/agent/farmers/models/agent_farmer.dart';
import 'package:mobile_app/features/agent/theme/agent_colors.dart';

class ExpertDetailsPage extends ConsumerWidget {
  final Expert expert;
  final AgentFarmer? assistedFarmer;

  const ExpertDetailsPage({
    super.key,
    required this.expert,
    this.assistedFarmer,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: assistedFarmer == null
          ? AppColors.background
          : AgentColors.background,
      appBar: AppBar(
        title: const Text('Expert Profile'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileHeader(),
            const SizedBox(height: 24),
            _buildAvailability(),
            const SizedBox(height: 24),
            _buildSectionTitle('About the Expert'),
            const SizedBox(height: 10),
            _buildDescription(),
            const SizedBox(height: 24),
            _buildSectionTitle('Specializations'),
            const SizedBox(height: 12),
            _buildSpecializations(),
            const SizedBox(height: 24),
            _buildSectionTitle('Professional Information'),
            const SizedBox(height: 12),
            _buildInformationRow(
              Icons.business_outlined,
              'Organization',
              expert.organization.isEmpty
                  ? 'Not provided'
                  : expert.organization,
            ),
            _buildInformationRow(
              Icons.location_on_outlined,
              'Location',
              expert.location,
            ),
            _buildInformationRow(
              Icons.work_outline,
              'Experience',
              '${expert.yearsOfExperience} years',
            ),
            const SizedBox(height: 28),
            PrimaryButton(
              label: 'Ask a question',
              icon: Icons.chat_outlined,
              isExpanded: true,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ExpertQuestionPage(
                    expert: expert,
                    assistedFarmer: assistedFarmer,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _requestConsultation(context, ref),
                icon: const Icon(Icons.calendar_month_outlined),
                label: const Text('Request a consultation'),
              ),
            ),
            const SizedBox(height: 12),
            const Center(
              child: Text(
                'Demo requests are saved on this device. No payment or external message is sent.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Center(
      child: Column(
        children: [
          CircleAvatar(
            radius: 48,
            backgroundColor: AppColors.primaryLight,
            child: Text(
              _getInitials(expert.fullName),
              style: const TextStyle(
                color: AppColors.primaryDark,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  expert.fullName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (expert.isVerified) ...[
                const SizedBox(width: 6),
                const Icon(Icons.verified, color: AppColors.info, size: 20),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(
            expert.professionalTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvailability() {
    final color = expert.isAvailable
        ? AppColors.success
        : AppColors.textSecondary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(Icons.circle, size: 10, color: color),
          const SizedBox(width: 10),
          Text(
            expert.isAvailable
                ? 'Currently available'
                : 'Currently unavailable',
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildDescription() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        expert.description.isEmpty
            ? 'No professional description provided.'
            : expert.description,
        style: const TextStyle(
          fontSize: 14,
          height: 1.6,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildSpecializations() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: expert.specializations.map((specialization) {
        return _buildSpecializationChip(specialization);
      }).toList(),
    );
  }

  Widget _buildSpecializationChip(ExpertSpecialization specialization) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        specialization.label,
        style: const TextStyle(
          color: AppColors.primaryDark,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildInformationRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _requestConsultation(BuildContext context, WidgetRef ref) async {
    final actor = ref.read(currentUserProvider);
    final assisted = actor?.role.isAgent == true ? assistedFarmer : null;
    if (actor == null ||
        !(actor.role.isFarmer || (actor.role.isAgent && assisted != null))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Choose an assigned farmer before requesting support.'),
        ),
      );
      return;
    }

    final details = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) =>
          _ConsultationRequestDialog(assistedFarmerName: assisted?.fullName),
    );
    if (details == null || !context.mounted) return;

    final farmerId = assisted?.id ?? actor.id;
    final farmerName = assisted?.fullName ?? actor.fullName;

    ref
        .read(consultationsProvider.notifier)
        .add(
          ExpertConsultation(
            id: 'CONS-${DateTime.now().microsecondsSinceEpoch}',
            farmerId: farmerId,
            farmerName: farmerName,
            expertId: expert.id,
            expertName: expert.fullName,
            topic: details['topic']!,
            description: details['description']!,
            requestedAt: DateTime.now(),
            assistedByAgentId: assisted == null ? null : actor.id,
            farmerApprovalAt: assisted == null ? null : DateTime.now(),
          ),
        );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Demo consultation request sent.')),
    );
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));

    if (parts.isEmpty || parts.first.isEmpty) {
      return 'EX';
    }

    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class _ConsultationRequestDialog extends StatefulWidget {
  final String? assistedFarmerName;

  const _ConsultationRequestDialog({this.assistedFarmerName});

  @override
  State<_ConsultationRequestDialog> createState() =>
      _ConsultationRequestDialogState();
}

class _ConsultationRequestDialogState
    extends State<_ConsultationRequestDialog> {
  final _formKey = GlobalKey<FormState>();
  final _topicController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _consentGiven = false;

  @override
  void dispose() {
    _topicController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.assistedFarmerName == null
          ? 'Request consultation'
          : 'Request for ${widget.assistedFarmerName}',
    ),
    content: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: _topicController,
            decoration: const InputDecoration(labelText: 'Topic'),
            validator: (value) =>
                value == null || value.trim().isEmpty ? 'Enter a topic.' : null,
          ),
          if (widget.assistedFarmerName != null)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _consentGiven,
              onChanged: (value) =>
                  setState(() => _consentGiven = value ?? false),
              title: const Text('Farmer approved this request'),
            ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _descriptionController,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Describe what help you need',
              alignLabelWithHint: true,
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Add a short description.'
                : null,
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (!_formKey.currentState!.validate()) return;
          if (widget.assistedFarmerName != null && !_consentGiven) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Confirm the farmer’s approval first.'),
              ),
            );
            return;
          }
          Navigator.pop(context, {
            'topic': _topicController.text.trim(),
            'description': _descriptionController.text.trim(),
          });
        },
        child: const Text('Send request'),
      ),
    ],
  );
}
