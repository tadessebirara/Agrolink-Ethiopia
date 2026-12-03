import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/features/authentication/data/auth_provider.dart';
import 'package:mobile_app/models/user_role.dart';

void main() {
  test(
    'created account can log out and log in with the same credentials',
    () async {
      final auth = AuthProvider();

      final created = await auth.signup(
        fullName: 'Test Farmer',
        phoneNumber: '+251911111111',
        email: 'farmer@test.com',
        location: 'Bahir Dar',
        role: UserRole.farmer,
        password: 'secret6',
      );

      expect(created, isTrue);

      auth.logout();

      final loggedIn = await auth.login('farmer@test.com', 'secret6');

      expect(loggedIn, isTrue);
      expect(auth.currentUser?.email, 'farmer@test.com');
    },
  );

  test('created account rejects an incorrect password', () async {
    final auth = AuthProvider();

    await auth.signup(
      fullName: 'Test Buyer',
      phoneNumber: '+251922222222',
      email: 'buyer@test.com',
      location: 'Addis Ababa',
      role: UserRole.buyer,
      password: 'correct6',
    );

    auth.logout();

    final loggedIn = await auth.login('buyer@test.com', 'wrongpassword');

    expect(loggedIn, isFalse);
  });
}
