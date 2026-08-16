import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

/// Service responsible for user authentication and session management.
///
/// Uses [SharedPreferences] for local session persistence. In a production app,
/// this would be backed by a real authentication provider (Firebase Auth, etc.).
class AuthService {
  static const String _userKey = 'current_user';
  static const String _tokenKey = 'auth_token';

  /// Attempts to log in a user with the given credentials.
  ///
  /// Returns a [UserModel] on success.
  /// Throws [AuthException] on failure.
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    // TODO: Replace with real API call to your backend.
    // Simulating authentication for development.
    await Future.delayed(const Duration(seconds: 1));

    if (email.isEmpty || password.isEmpty) {
      throw AuthException('Email and password are required.');
    }

    // Demo: Create a user based on email domain for role detection.
    final UserRole role;
    if (email.contains('admin')) {
      role = UserRole.admin;
    } else if (email.contains('staff') || email.contains('hospital')) {
      role = UserRole.hospitalStaff;
    } else {
      role = UserRole.patient;
    }

    final user = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: email.split('@').first.replaceAll('.', ' ').toUpperCase(),
      email: email,
      role: role,
      createdAt: DateTime.now(),
    );

    // Persist session locally.
    await _saveUserSession(user);
    return user;
  }

  /// Registers a new user with role selection.
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    // TODO: Replace with real API call.
    await Future.delayed(const Duration(seconds: 1));

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      throw AuthException('All fields are required.');
    }

    if (password.length < 6) {
      throw AuthException('Password must be at least 6 characters.');
    }

    final user = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      email: email,
      role: role,
      createdAt: DateTime.now(),
    );

    await _saveUserSession(user);
    return user;
  }

  /// Logs out the current user and clears the session.
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.remove(_tokenKey);
  }

  /// Returns the currently authenticated user, or `null` if no session exists.
  Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    if (userJson == null) return null;

    try {
      return UserModel.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
    } catch (_) {
      await prefs.remove(_userKey);
      return null;
    }
  }

  /// Whether a user session currently exists.
  Future<bool> isAuthenticated() async {
    final user = await getCurrentUser();
    return user != null;
  }

  /// Persists the user session to local storage.
  Future<void> _saveUserSession(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
    await prefs.setString(_tokenKey, 'demo_token_${user.id}');
  }
}

/// Custom exception for authentication errors.
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => 'AuthException: $message';
}
