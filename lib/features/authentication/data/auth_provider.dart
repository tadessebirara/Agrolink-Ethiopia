import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/user.dart';
import '../../../shared/models/user_role.dart';
import '../../../shared/data/demo_users.dart';

class AuthState {
  final User? currentUser;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.currentUser,
    this.isLoading = false,
    this.error,
  });

  AuthState copyWith({
    User? currentUser,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      currentUser: currentUser ?? this.currentUser,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  bool get isLoggedIn => currentUser != null;
  UserRole? get currentRole => currentUser?.role;
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  Future<void> login(String phoneOrEmail, String password) async {
    state = state.copyWith(isLoading: true, error: null);

    await Future.delayed(const Duration(milliseconds: 800));

    final user = DemoUsers.getByPhone(phoneOrEmail) ??
        DemoUsers.users.firstWhere(
          (u) => u.email == phoneOrEmail,
          orElse: () => throw Exception('User not found'),
        );

    if (user.phoneNumber == phoneOrEmail || user.email == phoneOrEmail) {
      state = state.copyWith(
        currentUser: user.copyWith(lastLoginAt: DateTime.now()),
        isLoading: false,
      );
    } else {
      state = state.copyWith(
        isLoading: false,
        error: 'Invalid credentials. Try demo accounts.',
      );
    }
  }

  Future<void> signup({
    required String fullName,
    required String phoneNumber,
    required String email,
    required String location,
    required UserRole role,
    required String password,
    Map<String, dynamic>? roleSpecificData,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    await Future.delayed(const Duration(milliseconds: 1000));

    final newUser = User(
      id: '${role.name.toUpperCase().substring(0, 3)}${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
      fullName: fullName,
      phoneNumber: phoneNumber,
      email: email,
      location: location,
      role: role,
      isVerified: role == UserRole.agent || role == UserRole.expert,
      createdAt: DateTime.now(),
      roleSpecificData: roleSpecificData ?? {},
    );

    state = state.copyWith(
      currentUser: newUser,
      isLoading: false,
    );
  }

  void logout() {
    state = const AuthState();
  }

  void updateProfile(User updatedUser) {
    state = state.copyWith(currentUser: updatedUser);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authProvider).currentUser;
});

final currentRoleProvider = Provider<UserRole?>((ref) {
  return ref.watch(authProvider).currentUser?.role;
});

final isLoggedInProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).isLoggedIn;
});