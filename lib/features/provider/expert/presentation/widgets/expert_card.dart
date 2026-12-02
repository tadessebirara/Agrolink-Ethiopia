import 'package:flutter/material.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/core/services/agri_images.dart';
import 'package:mobile_app/core/widgets/agri_image.dart';
import '../../models/agricultural_expert.dart';
import '../../models/expert_specialization.dart';

class ExpertCard extends StatelessWidget {
  final Expert expert;
  final VoidCallback onTap;

  const ExpertCard({super.key, required this.expert, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final backgroundImageUrl = _getExpertBackgroundImageUrl(expert);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // Background agricultural image
            Positioned.fill(
              child: AgriImage(
                imageUrl: backgroundImageUrl,
                fit: BoxFit.cover,
                memCacheWidth: 400,
                memCacheHeight: 300,
              ),
            ),
            // Gradient overlay for text readability
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withValues(alpha: 0.75),
                      Colors.black.withValues(alpha: 0.4),
                      Colors.transparent,
                    ],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                ),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildAvatar(),
                      const SizedBox(width: 12),
                      Expanded(child: _buildExpertInformation()),
                      if (expert.isVerified)
                        const Icon(
                          Icons.verified,
                          color: Colors.white,
                          size: 20,
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  _buildSpecializations(),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 17,
                        color: Colors.white70,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          expert.location,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.work_outline,
                        size: 17,
                        color: Colors.white70,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${expert.yearsOfExperience} years',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Icon(
                        Icons.circle,
                        size: 9,
                        color: expert.isAvailable
                            ? AppColors.success
                            : Colors.white54,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        expert.isAvailable
                            ? 'Available'
                            : 'Currently unavailable',
                        style: TextStyle(
                          color: expert.isAvailable
                              ? AppColors.success
                              : Colors.white54,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      const Text(
                        'View Profile',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward,
                        size: 16,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return CircleAvatar(
      radius: 27,
      backgroundColor: Colors.white.withValues(alpha: 0.2),
      child: Text(
        _getInitials(expert.fullName),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildExpertInformation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          expert.fullName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          expert.professionalTitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13, color: Colors.white70),
        ),
        if (expert.organization.isNotEmpty) ...[
          const SizedBox(height: 3),
          Text(
            expert.organization,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: Colors.white60),
          ),
        ],
      ],
    );
  }

  Widget _buildSpecializations() {
    final displayedSpecializations = expert.specializations.take(3).toList();

    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: [
        ...displayedSpecializations.map(
          (specialization) => _buildSpecializationChip(specialization),
        ),
        if (expert.specializations.length > 3)
          _buildMoreChip(expert.specializations.length - 3),
      ],
    );
  }

  Widget _buildSpecializationChip(ExpertSpecialization specialization) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Text(
        specialization.label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildMoreChip(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '+$count more',
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 11,
          fontWeight: FontWeight.w500,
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

  String _getExpertBackgroundImageUrl(Expert expert) {
    // Use expert ID hash for consistent image selection
    final index = expert.id.hashCode.abs();
    final primarySpec = expert.specializations.isNotEmpty
        ? expert.specializations.first
        : ExpertSpecialization.cropProduction;

    return AgriImages.getExpertSpecializationImage(primarySpec, index);
  }
}
