import 'package:flutter/material.dart';

import 'package:mobile_app/features/authentication/presentation/pages/login_page.dart';
import 'package:mobile_app/features/authentication/presentation/pages/role_selection_page.dart';
import 'package:mobile_app/features/home/presentation/pages/role_based_main_page.dart';
import 'package:mobile_app/routes/route_names.dart';

abstract final class AppRouter {
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRouteNames.home:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const RoleBasedMainPage(),
        );
      case AppRouteNames.signIn:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const LoginPage(),
        );
      case AppRouteNames.roleSelection:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const RoleSelectionPage(),
        );
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => _UnknownRoutePage(routeName: settings.name),
        );
    }
  }
}

class _UnknownRoutePage extends StatelessWidget {
  final String? routeName;

  const _UnknownRoutePage({this.routeName});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Page not found')),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'The requested page${routeName == null ? '' : ' ($routeName)'} is not available.',
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
}
