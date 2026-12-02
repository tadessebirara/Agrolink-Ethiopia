import 'package:flutter/material.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/core/constants/app_dimensions.dart';
import 'package:mobile_app/core/widgets/primary_button.dart';
import '../../models/farmer_profile.dart';

class FarmerInterestsPage extends StatefulWidget {
  final List<AgriculturalInterest> initialInterests;
  final ValueChanged<List<AgriculturalInterest>> onSave;
  final VoidCallback? onSkip;

  const FarmerInterestsPage({
    super.key,
    this.initialInterests = const [],
    required this.onSave,
    this.onSkip,
  });

  @override
  State<FarmerInterestsPage> createState() => _FarmerInterestsPageState();
}

class _FarmerInterestsPageState extends State<FarmerInterestsPage> {
  late Set<AgriculturalInterest> _selectedInterests;

  @override
  void initState() {
    super.initState();
    _selectedInterests = {...widget.initialInterests};
  }

  void _toggleInterest(AgriculturalInterest interest) {
    setState(() {
      if (_selectedInterests.contains(interest)) {
        _selectedInterests.remove(interest);
      } else {
        _selectedInterests.add(interest);
      }
    });
  }

  void _saveInterests() {
    if (_selectedInterests.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one interest.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    widget.onSave(List.unmodifiable(_selectedInterests));
  }

  @override
  Widget build(BuildContext context) {
    final interests = AgriculturalInterest.values;

    return Scaffold(
      appBar: AppBar(title: const Text('Agricultural Interests')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(AppDimensions.radius16),
                ),
                child: const Icon(
                  Icons.agriculture_outlined,
                  color: AppColors.primary,
                  size: 34,
                ),
              ),

              const SizedBox(height: 24),

              Text(
                'What agricultural activities are you involved in?',
                style: Theme.of(context).textTheme.headlineSmall,
              ),

              const SizedBox(height: 10),

              Text(
                'Select all the activities that apply to you. '
                'You can update your interests anytime.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),

              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Available interests',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    '${_selectedInterests.length} selected',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Wrap(
                spacing: 10,
                runSpacing: 12,
                children: interests.map((interest) {
                  final isSelected = _selectedInterests.contains(interest);

                  return FilterChip(
                    label: Text(interest.label),
                    selected: isSelected,
                    showCheckmark: true,
                    selectedColor: AppColors.primaryLight,
                    checkmarkColor: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    side: BorderSide(
                      color: isSelected ? AppColors.primary : AppColors.border,
                    ),
                    labelStyle: TextStyle(
                      color: isSelected
                          ? AppColors.primaryDark
                          : AppColors.textPrimary,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                    onSelected: (_) => _toggleInterest(interest),
                  );
                }).toList(),
              ),

              const SizedBox(height: 32),

              PrimaryButton(
                label: 'Save Interests',
                icon: Icons.check_circle_outline,
                onPressed: _saveInterests,
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: widget.onSkip,
                  child: const Text('Skip for now'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
