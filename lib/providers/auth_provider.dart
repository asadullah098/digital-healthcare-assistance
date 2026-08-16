import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

// ─── Auth Service Provider ───────────────────────────────────────────────────
/// Singleton provider for the [AuthService].
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

// ─── Auth State ──────────────────────────────────────────────────────────────
/// Represents the current authentication state of the application.
class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? errorMessage;
  final bool isAuthenticated;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.errorMessage,
    this.isAuthenticated = false,
  });

  AuthState copyWith({
    UserModel? user,
    bool? isLoading,
    String? errorMessage,
    bool? isAuthenticated,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}

// ─── Auth Notifier ───────────────────────────────────────────────────────────
/// Notifier managing authentication state transitions.
class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    // Check for existing session on initialization.
    _checkExistingSession();
    return const AuthState();
  }

  AuthService get _authService => ref.read(authServiceProvider);

  /// Checks for an existing persisted session on app launch.
  Future<void> _checkExistingSession() async {
    state = state.copyWith(isLoading: true);
    try {
      final user = await _authService.getCurrentUser();
      if (user != null) {
        state = AuthState(
          user: user,
          isAuthenticated: true,
          isLoading: false,
        );
      } else {
        state = const AuthState(isLoading: false);
      }
    } catch (e) {
      state = AuthState(isLoading: false, errorMessage: e.toString());
    }
  }

  /// Logs in a user with email and password.
  Future<void> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final user = await _authService.login(
        email: email,
        password: password,
      );
      state = AuthState(
        user: user,
        isAuthenticated: true,
        isLoading: false,
      );
    } on AuthException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'An unexpected error occurred.',
      );
    }
  }

  /// Registers a new user.
  Future<void> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final user = await _authService.register(
        name: name,
        email: email,
        password: password,
        role: role,
      );
      state = AuthState(
        user: user,
        isAuthenticated: true,
        isLoading: false,
      );
    } on AuthException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Registration failed. Please try again.',
      );
    }
  }

  /// Logs out the current user and clears state.
  Future<void> logout() async {
    await _authService.logout();
    state = const AuthState();
  }

  /// Clears any error messages from the state.
  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

// ─── Provider ────────────────────────────────────────────────────────────────
/// The primary authentication state provider used throughout the app.
final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
