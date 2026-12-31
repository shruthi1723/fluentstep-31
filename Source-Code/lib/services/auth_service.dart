import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthUser {
  final String id;
  final String email;
  final String displayName;
  final bool isGuest;
  final String? photoPath;
  final String learningGoal;

  const AuthUser({
    required this.id,
    required this.email,
    required this.displayName,
    this.isGuest = false,
    this.photoPath,
    this.learningGoal = 'Everyday Conversation',
  });

  AuthUser copyWith({
    String? id,
    String? email,
    String? displayName,
    bool? isGuest,
    String? photoPath,
    bool clearPhoto = false,
    String? learningGoal,
  }) {
    return AuthUser(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      isGuest: isGuest ?? this.isGuest,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      learningGoal: learningGoal ?? this.learningGoal,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'displayName': displayName,
        'isGuest': isGuest,
        'photoPath': photoPath,
        'learningGoal': learningGoal,
      };

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        id: json['id'] as String? ?? 'guest',
        email: json['email'] as String? ?? '',
        displayName: json['displayName'] as String? ?? 'Learner',
        isGuest: json['isGuest'] as bool? ?? false,
        photoPath: json['photoPath'] as String?,
        learningGoal:
            json['learningGoal'] as String? ?? 'Everyday Conversation',
      );
}

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

/// Reliable local authentication & persistent profile service that can be
/// paired with Firebase Auth when Firebase initialization is configured.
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
      photoPath: entry['photoPath'],
      learningGoal: entry['learningGoal'] ?? 'Everyday Conversation',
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
      'learningGoal': 'Everyday Conversation',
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

  Future<AuthUser> updateProfile({
    required AuthUser current,
    required String displayName,
    required String email,
    String? photoPath,
    required String learningGoal,
  }) async {
    final normalized = email.trim().toLowerCase();
    final updated = current.copyWith(
      displayName: displayName.trim(),
      email: normalized,
      photoPath: photoPath,
      learningGoal: learningGoal,
    );

    if (!current.isGuest) {
      final accounts = _loadAccounts();
      final existing = accounts.remove(current.email.trim().toLowerCase());
      if (existing != null) {
        existing['name'] = updated.displayName;
        existing['learningGoal'] = updated.learningGoal;
        if (updated.photoPath != null) {
          existing['photoPath'] = updated.photoPath!;
        }
        accounts[normalized] = existing;
        await _saveAccounts(accounts);
      }
    }

    await _saveSession(updated);
    return updated;
  }

  Future<void> deleteAccount(AuthUser current) async {
    if (!current.isGuest) {
      final accounts = _loadAccounts();
      accounts.remove(current.email.trim().toLowerCase());
      await _saveAccounts(accounts);
    }
    await signOut();
  }

  Future<void> sendPasswordReset(String email) async {
    final normalized = email.trim().toLowerCase();
    if (!normalized.contains('@') || !normalized.contains('.')) {
      throw const AuthException('Please enter a valid email address.');
    }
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
