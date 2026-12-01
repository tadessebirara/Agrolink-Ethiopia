import 'package:flutter/material.dart';
import '../../../models/user.dart';
import '../../../shared/data/demo_users.dart';

class AuthProvider extends ChangeNotifier {
  User? _user;
  bool _isLoading = false;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 600));

    try {
      // Find user in your existing demo data
      final found = DemoUsers.users.firstWhere(
        (u) => u.email.toLowerCase() == email.trim().toLowerCase(),
      );

      // Demo password check (any password >= 4 chars works)
      if (password.length >= 4) {
        _user = found;
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (_) {
      // User not found
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  void logout() {
    _user = null;
    notifyListeners();
  }
}
