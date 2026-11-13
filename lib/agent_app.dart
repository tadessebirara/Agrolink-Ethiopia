import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/agent/splash/presentation/pages/agent_splash_screen.dart';

class AgroLinkAgentApp extends StatelessWidget {
  const AgroLinkAgentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgroLink Agent',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AgentSplashScreen(),
    );
  }
}
