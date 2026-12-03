import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/models/user.dart';
import 'package:mobile_app/models/user_role.dart';

import '../../../shared/data/demo_users.dart';

class AuthProvider extends ChangeNotifier {
  static final Map<String, User> _registeredUsers = <String, User>{};
  static final Map<String, String> _registeredPasswords = <String, String>{};

  User? _user;
  bool _isLoading = false;

  // --------------------------------------------------
  // GETTERS
  // --------------------------------------------------

  User? get user => _user;

  User? get currentUser => _user;

  bool get isLoading => _isLoading;

  bool get isLoggedIn => _user != null;

  // Current authenticated user's role.
  UserRole? get currentRole => _user?.role;

  // Role-based access shortcuts.
  bool get isFarmer => _user?.isFarmer ?? false;

  bool get isBuyer => _user?.isBuyer ?? false;

  bool get isAgent => _user?.isAgent ?? false;

  bool get isSupplier => _user?.isSupplier ?? false;

  bool get isTrader => _user?.isTrader ?? false;

  bool get isExpert => _user?.isExpert ?? false;

  // --------------------------------------------------
  // LOGIN
  // --------------------------------------------------

  Future<bool> login(String email, String password) async {
    // Prevent multiple simultaneous login attempts.
    if (_isLoading) return false;

    final normalizedEmail = email.trim().toLowerCase();

    // Validate input.
    if (!_isValidEmail(normalizedEmail) || !_isValidPassword(password)) {
      return false;
    }

    _isLoading = true;
    notifyListeners();

    try {
      // Simulate network delay for demo authentication.
      await Future.delayed(const Duration(milliseconds: 600));

      // Find the user in demo data or accounts created during this session.
      final matchingUsers = DemoUsers.users.where(
        (demoUser) => demoUser.email.trim().toLowerCase() == normalizedEmail,
      );

      if (matchingUsers.isNotEmpty) {
        if (password != '1234') return false;
        _user = matchingUsers.first;
        return true;
      }

      final registeredUser = _registeredUsers[normalizedEmail];
      if (registeredUser == null) return false;
      if (_registeredPasswords[normalizedEmail] != password) return false;

      _user = registeredUser;
      return true;
    } catch (error) {
      debugPrint('Demo login error: $error');
      _user = null;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signup({
    required String fullName,
    required String phoneNumber,
    required String email,
    required String location,
    required UserRole role,
    required String password,
    Map<String, dynamic> roleSpecificData = const {},
  }) async {
    if (_isLoading ||
        fullName.trim().isEmpty ||
        phoneNumber.trim().isEmpty ||
        location.trim().isEmpty ||
        !_isValidEmail(email.trim().toLowerCase()) ||
        !_isValidPassword(password)) {
      return false;
    }

    final normalizedEmail = email.trim().toLowerCase();
    if (DemoUsers.users.any(
          (demoUser) => demoUser.email.toLowerCase() == normalizedEmail,
        ) ||
        _registeredUsers.containsKey(normalizedEmail)) {
      return false;
    }

    _isLoading = true;
    notifyListeners();
    try {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      _user = User(
        id: 'DEMO_${DateTime.now().millisecondsSinceEpoch}',
        fullName: fullName.trim(),
        phoneNumber: phoneNumber.trim(),
        email: normalizedEmail,
        location: location.trim(),
        role: role,
        createdAt: DateTime.now(),
        roleSpecificData: Map<String, dynamic>.unmodifiable(roleSpecificData),
      );
      // Register the user and password for future login validation.
      _registeredUsers[normalizedEmail] = _user!;
      _registeredPasswords[normalizedEmail] = password;
      return true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool updateProfile({
    required String fullName,
    required String phoneNumber,
    required String location,
  }) {
    final current = _user;
    if (current == null ||
        fullName.trim().isEmpty ||
        phoneNumber.trim().isEmpty ||
        location.trim().isEmpty) {
      return false;
    }

    _user = current.copyWith(
      fullName: fullName.trim(),
      phoneNumber: phoneNumber.trim(),
      location: location.trim(),
    );
    notifyListeners();
    return true;
  }

  // --------------------------------------------------
  // INPUT VALIDATION
  // --------------------------------------------------

  bool _isValidEmail(String email) {
    if (email.isEmpty) return false;

    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    return emailPattern.hasMatch(email);
  }

  bool _isValidPassword(String password) {
    // This is only a basic demo input check.
    return password.trim().length >= 4;
  }

  // --------------------------------------------------
  // PERMISSION CHECK
  // --------------------------------------------------

  bool hasPermission(String permission) {
    if (_user == null) return false;

    return _user!.hasPermission(permission);
  }

  // --------------------------------------------------
  // LOGOUT
  // --------------------------------------------------

  void logout() {
    if (_user == null) return;

    _user = null;
    notifyListeners();
  }

  // --------------------------------------------------
  // RESET AUTHENTICATION STATE
  // --------------------------------------------------

  void reset() {
    _user = null;
    _isLoading = false;
    _registeredUsers.clear();
    _registeredPasswords.clear();
    notifyListeners();
  }
}

final authProvider = ChangeNotifierProvider<AuthProvider>((ref) {
  return AuthProvider();
});

final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authProvider).currentUser;
});
