import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile_app/core/theme/app_theme.dart';
import 'package:mobile_app/features/authentication/data/auth_provider.dart';
import 'package:mobile_app/features/home/presentation/pages/role_based_main_page.dart';
import 'package:mobile_app/models/user.dart';
import 'package:mobile_app/shared/data/demo_users.dart';

void main() {
  const accounts = <String, String>{
    'Farmer': 'abebe.kebede@demo.agrolink.et',
    'Agent': 'samuel.bekele@moa.gov.et',
    'Supplier': 'tadesse@ethioagriinputs.com',
    'Expert': 'abebe.mekonnen@eiar.gov.et',
  };
  const sizes = <Size>[Size(320, 640), Size(360, 800), Size(430, 932)];

  for (final account in accounts.entries) {
    testWidgets('${account.key} dashboard fits common phone widths', (
      WidgetTester tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = sizes.first;
      final user = DemoUsers.users.firstWhere(
        (user) => user.email == account.value,
      );
      final auth = _TestAuthProvider(user);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [authProvider.overrideWith((ref) => auth)],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const RoleBasedMainPage(),
          ),
        ),
      );

      for (final size in sizes) {
        tester.view.physicalSize = size;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.byType(NavigationBar), findsOneWidget);
        final layoutException = tester.takeException();
        expect(layoutException, isNull, reason: '${account.key} at $size');
      }

      await tester.pumpWidget(const SizedBox.shrink());
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }
}

class _TestAuthProvider extends AuthProvider {
  _TestAuthProvider(this._user);

  final User _user;

  @override
  User get currentUser => _user;
}
