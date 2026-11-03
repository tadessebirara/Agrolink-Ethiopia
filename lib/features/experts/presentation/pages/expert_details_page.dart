import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../models/agricultural_expert.dart';
import '../../models/expert_specialization.dart';

class ExpertDetailsPage extends StatelessWidget {
  final Expert expert;

  const ExpertDetailsPage({super.key, required this.expert});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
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
              label: 'Contact Expert',
              icon: Icons.chat_outlined,
              isExpanded: true,
              onPressed: () => _contactExpert(context),
            ),
            const SizedBox(height: 12),
            const Center(
              child: Text(
                'Contact functionality will be connected in a future integration.',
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

  void _contactExpert(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Expert contact will be available after backend integration.',
        ),
      ),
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
