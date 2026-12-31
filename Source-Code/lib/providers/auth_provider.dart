import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => const AuthService());

class AuthState {
  final AuthUser? user;
  final bool isLoading;
  final String? errorMessage;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.errorMessage,
  });

  AuthState copyWith({
    AuthUser? user,
    bool clearUser = false,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    final service = ref.watch(authServiceProvider);
    return AuthState(user: service.currentUser);
  }

  Future<bool> signIn(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await ref
          .read(authServiceProvider)
          .signIn(email: email, password: password);
      state = state.copyWith(user: user, isLoading: false);
      return true;
    } on AuthException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to sign in right now.',
      );
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await ref.read(authServiceProvider).register(
            displayName: name,
            email: email,
            password: password,
          );
      state = state.copyWith(user: user, isLoading: false);
      return true;
    } on AuthException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to create account right now.',
      );
      return false;
    }
  }

  Future<String?> resetPassword(String email) async {
    try {
      await ref.read(authServiceProvider).sendPasswordReset(email);
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to send reset link.';
    }
  }

  Future<void> continueAsGuest() async {
    final guest = await ref.read(authServiceProvider).continueAsGuest();
    state = state.copyWith(user: guest, clearError: true);
  }

  Future<bool> updateProfile({
    required String displayName,
    required String email,
    String? photoPath,
    required String learningGoal,
  }) async {
    final current = state.user ??
        const AuthUser(
          id: 'guest',
          email: '',
          displayName: 'Guest Learner',
          isGuest: true,
        );
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final updated = await ref.read(authServiceProvider).updateProfile(
            current: current,
            displayName: displayName,
            email: email,
            photoPath: photoPath,
            learningGoal: learningGoal,
          );
      state = state.copyWith(user: updated, isLoading: false);
      return true;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to update profile.',
      );
      return false;
    }
  }

  Future<void> deleteAccount() async {
    final current = state.user;
    if (current != null) {
      await ref.read(authServiceProvider).deleteAccount(current);
    }
    state = state.copyWith(clearUser: true, clearError: true);
  }

  Future<void> signOut() async {
    await ref.read(authServiceProvider).signOut();
    state = state.copyWith(clearUser: true, clearError: true);
  }
}
