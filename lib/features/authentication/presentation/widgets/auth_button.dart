import 'package:flutter/material.dart';

import '../../../../core/widgets/primary_button.dart';

class AuthButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool isLoading;
  final VoidCallback? onPressed;

  const AuthButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) => PrimaryButton(
    label: label,
    icon: icon,
    isLoading: isLoading,
    isExpanded: true,
    onPressed: onPressed,
  );
}
