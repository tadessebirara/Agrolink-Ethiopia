import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/features/authentication/data/auth_provider.dart';
import 'package:mobile_app/features/agent/theme/agent_colors.dart';
import '../../models/expert_consultation.dart';
import '../providers/consultation_provider.dart';

class MyConsultationsPage extends ConsumerStatefulWidget {
  final Set<String>? assistedFarmerIds;

  const MyConsultationsPage({super.key, this.assistedFarmerIds});

  @override
  ConsumerState<MyConsultationsPage> createState() =>
      _MyConsultationsPageState();
}

class _MyConsultationsPageState extends ConsumerState<MyConsultationsPage> {
  void _advance(ExpertConsultation consultation, ConsultationStatus status) {
    ref
        .read(consultationsProvider.notifier)
        .update(consultation.copyWith(status: status));
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final isExpert = user?.role.isExpert ?? false;
    final isAgent =
        user?.role.isAgent == true && widget.assistedFarmerIds != null;
    final consultations = ref.watch(consultationsProvider).where((item) {
      if (user == null) return false;
      if (isExpert) return item.expertId == user.id;
      if (isAgent) return widget.assistedFarmerIds!.contains(item.farmerId);
      return item.farmerId == user.id;
    }).toList();

    return Scaffold(
      backgroundColor: isAgent ? AgentColors.background : AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isExpert
                        ? 'Consultation requests'
                        : isAgent
                        ? 'Farmer consultations'
                        : 'My consultations',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    isExpert
                        ? 'Review requests assigned to your expert profile.'
                        : isAgent
                        ? 'Follow up on consultations for assigned farmers.'
                        : 'Follow the status of your consultation requests.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Expanded(
              child: consultations.isEmpty
                  ? const _ConsultationEmptyState()
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      itemCount: consultations.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) => _ConsultationCard(
                        consultation: consultations[index],
                        isExpert: isExpert,
                        onAdvance: (status) =>
                            _advance(consultations[index], status),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConsultationCard extends StatelessWidget {
  final ExpertConsultation consultation;
  final bool isExpert;
  final ValueChanged<ConsultationStatus> onAdvance;

  const _ConsultationCard({
    required this.consultation,
    required this.isExpert,
    required this.onAdvance,
  });

  @override
  Widget build(BuildContext context) {
    final color = switch (consultation.status) {
      ConsultationStatus.requested => AppColors.warning,
      ConsultationStatus.accepted ||
      ConsultationStatus.scheduled => AppColors.info,
      ConsultationStatus.completed => AppColors.success,
      ConsultationStatus.cancelled => AppColors.textSecondary,
    };
    final nextStatus = switch (consultation.status) {
      ConsultationStatus.requested => ConsultationStatus.accepted,
      ConsultationStatus.accepted => ConsultationStatus.scheduled,
      ConsultationStatus.scheduled => ConsultationStatus.completed,
      ConsultationStatus.completed || ConsultationStatus.cancelled => null,
    };
    final action = switch (consultation.status) {
      ConsultationStatus.requested => 'Accept request',
      ConsultationStatus.accepted => 'Schedule',
      ConsultationStatus.scheduled => 'Mark completed',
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
              '${isExpert ? 'Farmer' : 'Expert'}: ${isExpert ? consultation.farmerName : consultation.expertName}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            Text(consultation.description),
            if (isExpert && nextStatus != null && action != null) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonal(
                  onPressed: () => onAdvance(nextStatus),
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

class _ConsultationEmptyState extends StatelessWidget {
  const _ConsultationEmptyState();

  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(32),
      child: Text(
        'No consultation requests yet. Requests created in demo mode appear here.',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.textSecondary, height: 1.5),
      ),
    ),
  );
}
