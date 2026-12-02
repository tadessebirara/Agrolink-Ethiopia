import 'package:flutter/material.dart';

import 'package:mobile_app/features/home/presentation/pages/role_based_main_page.dart';

/// Compatibility entry point for older agent-specific navigation.
/// Agent accounts use the same role-aware shell as every other demo role.
class AgentMainPage extends StatelessWidget {
  const AgentMainPage({super.key});

  @override
  Widget build(BuildContext context) => const RoleBasedMainPage();
}
