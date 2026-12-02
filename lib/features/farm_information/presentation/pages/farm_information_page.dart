import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/demo_banner.dart';
import '../../../../features/authentication/data/auth_provider.dart';
import '../widgets/farm_information_card.dart';

class FarmInformationPage extends ConsumerWidget {
  const FarmInformationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null || !user.role.isFarmer) {
      return Scaffold(
        appBar: AppBar(title: const Text('Farm information')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Sign in with a farmer demo account to view farm details.',
            ),
          ),
        ),
      );
    }

    final farm = user.roleSpecificData;
    final farmName = farm['farmName']?.toString() ?? 'Demo farm';
    final farmSize = farm['farmSizeHectares']?.toString() ?? 'Not provided';
    final crops = _stringList(farm['crops']);
    final livestock = _stringList(farm['livestock']);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Farm information')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const DemoBanner(),
            const SizedBox(height: 16),
            FarmSummaryCard(
              name: farmName,
              location: user.location,
              sizeInHectares: farmSize,
            ),
            const SizedBox(height: 14),
            FarmDetailSection(title: 'Crops', values: crops),
            const SizedBox(height: 12),
            FarmDetailSection(title: 'Livestock', values: livestock),
            const SizedBox(height: 12),
            const Text(
              'These details come from the signed-in sample profile. Changes are not saved in this demo.',
              style: TextStyle(
                color: AppColors.textSecondary,
                height: 1.45,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<String> _stringList(Object? value) {
    if (value is! List) return const [];
    return value.map((item) => item.toString()).toList(growable: false);
  }
}
