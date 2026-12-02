import 'package:flutter/material.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/features/provider/expert/models/expert_consultation.dart';

class ConsultationCard extends StatelessWidget {
  final ExpertConsultation consultation;
  final bool showFarmer;
  final ValueChanged<ConsultationStatus>? onAdvance;

  const ConsultationCard({
    super.key,
    required this.consultation,
    this.showFarmer = false,
    this.onAdvance,
  });

  @override
  Widget build(BuildContext context) {
    final (color, action) = switch (consultation.status) {
      ConsultationStatus.requested => (AppColors.warning, 'Accept request'),
      ConsultationStatus.accepted => (AppColors.info, 'Schedule'),
      ConsultationStatus.scheduled => (AppColors.info, 'Mark completed'),
      ConsultationStatus.completed => (AppColors.success, null),
      ConsultationStatus.cancelled => (AppColors.textSecondary, null),
    };
    final nextStatus = switch (consultation.status) {
      ConsultationStatus.requested => ConsultationStatus.accepted,
      ConsultationStatus.accepted => ConsultationStatus.scheduled,
      ConsultationStatus.scheduled => ConsultationStatus.completed,
      ConsultationStatus.completed || ConsultationStatus.cancelled => null,
    };

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    consultation.topic,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  consultation.status.label,
                  style: TextStyle(color: color, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${showFarmer ? 'Farmer' : 'Expert'}: ${showFarmer ? consultation.farmerName : consultation.expertName}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            Text(consultation.description),
            if (showFarmer &&
                nextStatus != null &&
                action != null &&
                onAdvance != null) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonal(
                  onPressed: () => onAdvance!(nextStatus),
                  child: Text(action),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
