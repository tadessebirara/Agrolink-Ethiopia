import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class FarmSummaryCard extends StatelessWidget {
  final String name;
  final String location;
  final String sizeInHectares;

  const FarmSummaryCard({
    super.key,
    required this.name,
    required this.location,
    required this.sizeInHectares,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.agriculture_rounded,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 14),
            Text(name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(location, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.square_foot_outlined, size: 18),
                const SizedBox(width: 8),
                Text(
                  '$sizeInHectares hectares',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class FarmDetailSection extends StatelessWidget {
  final String title;
  final List<String> values;

  const FarmDetailSection({
    super.key,
    required this.title,
    required this.values,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            if (values.isEmpty)
              Text(
                'No demo information provided yet.',
                style: Theme.of(context).textTheme.bodyMedium,
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: values
                    .map((value) => Chip(label: Text(value)))
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }
}
