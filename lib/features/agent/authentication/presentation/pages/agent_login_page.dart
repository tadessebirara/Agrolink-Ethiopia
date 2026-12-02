import 'package:flutter/material.dart';

import 'package:mobile_app/features/authentication/presentation/pages/login_page.dart';

/// Compatibility entry point for projects that still navigate to agent login.
/// All roles share the same demo authentication flow.
class AgentLoginPage extends StatelessWidget {
  const AgentLoginPage({super.key});

  @override
  Widget build(BuildContext context) => const LoginPage();
}
