import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthUser {
  final String id;
  final String email;
  final String displayName;
  final bool isGuest;

  const AuthUser({
    required this.id,
    required this.email,
    required this.displayName,
    this.isGuest = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'displayName': displayName,
        'isGuest': isGuest,
      };

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        id: json['id'] as String? ?? 'guest',
        email: json['email'] as String? ?? '',
        displayName: json['displayName'] as String? ?? 'Learner',
        isGuest: json['isGuest'] as bool? ?? false,
      );
}

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

/// Reliable local authentication service that can be paired with Firebase Auth
/// when `google-services.json` / Firebase initialization is configured.
class AuthService {
  static const _keyCurrentUser = 'fluent_auth_current_user';
  static const _keyLocalAccounts = 'fluent_auth_local_accounts';

  final SharedPreferences? _prefs;

  const AuthService([this._prefs]);

  bool get isFirebaseConfigured => Firebase.apps.isNotEmpty;

  AuthUser? get currentUser {
    final raw = _prefs?.getString(_keyCurrentUser);
    if (raw == null) return null;
    try {
      return AuthUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Map<String, Map<String, String>> _loadAccounts() {
    final raw = _prefs?.getString(_keyLocalAccounts);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (key, value) => MapEntry(key, Map<String, String>.from(value as Map)),
      );
    } catch (_) {
      return {};
    }
  }

  Future<void> _saveAccounts(Map<String, Map<String, String>> accounts) async {
    await _prefs?.setString(_keyLocalAccounts, jsonEncode(accounts));
  }

  Future<void> _saveSession(AuthUser user) async {
    await _prefs?.setString(_keyCurrentUser, jsonEncode(user.toJson()));
  }

  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final accounts = _loadAccounts();
    final entry = accounts[normalized];
    if (entry == null) {
      throw const AuthException('No account found for this email.');
    }
    if (entry['password'] != password) {
      throw const AuthException('Incorrect password. Please try again.');
    }
    final user = AuthUser(
      id: entry['id'] ?? normalized,
      email: normalized,
      displayName: entry['name'] ?? normalized.split('@').first,
    );
    await _saveSession(user);
    return user;
  }

  Future<AuthUser> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final accounts = _loadAccounts();
    if (accounts.containsKey(normalized)) {
      throw const AuthException('An account with this email already exists.');
    }
    final id = 'local_${DateTime.now().millisecondsSinceEpoch}';
    accounts[normalized] = {
      'id': id,
      'name': displayName.trim(),
      'password': password,
    };
    await _saveAccounts(accounts);
    final user = AuthUser(
      id: id,
      email: normalized,
      displayName: displayName.trim(),
    );
    await _saveSession(user);
    return user;
  }

  Future<void> sendPasswordReset(String email) async {
    final normalized = email.trim().toLowerCase();
    if (!normalized.contains('@') || !normalized.contains('.')) {
      throw const AuthException('Please enter a valid email address.');
    }
    // In local mode we simulate sending reset instructions.
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }

  Future<AuthUser> continueAsGuest() async {
    const guest = AuthUser(
      id: 'guest',
      email: '',
      displayName: 'Guest Learner',
      isGuest: true,
    );
    await _saveSession(guest);
    return guest;
  }

  Future<void> signOut() async {
    await _prefs?.remove(_keyCurrentUser);
  }
}
