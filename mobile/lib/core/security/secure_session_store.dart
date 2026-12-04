import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Firebase session persisted in the platform keystore (Android Keystore / iOS Keychain).
/// Tokens are never written to shared preferences or logs.
class Session {
  const Session({required this.uid, required this.email, required this.idToken, required this.refreshToken, required this.expiresAt, required this.emailVerified});

  final String uid;
  final String email;
  final String idToken;
  final String refreshToken;
  final DateTime expiresAt;
  final bool emailVerified;

  bool get isExpiringSoon => DateTime.now().isAfter(expiresAt.subtract(const Duration(minutes: 2)));

  Session copyWith({String? idToken, String? refreshToken, DateTime? expiresAt, bool? emailVerified}) => Session(
        uid: uid,
        email: email,
        idToken: idToken ?? this.idToken,
        refreshToken: refreshToken ?? this.refreshToken,
        expiresAt: expiresAt ?? this.expiresAt,
        emailVerified: emailVerified ?? this.emailVerified,
      );

  Map<String, Object> toJson() => {
        'uid': uid,
        'email': email,
        'idToken': idToken,
        'refreshToken': refreshToken,
        'expiresAt': expiresAt.toIso8601String(),
        'emailVerified': emailVerified,
      };

  factory Session.fromJson(Map<String, dynamic> j) => Session(
        uid: j['uid'] as String,
        email: j['email'] as String,
        idToken: j['idToken'] as String,
        refreshToken: j['refreshToken'] as String,
        expiresAt: DateTime.parse(j['expiresAt'] as String),
        emailVerified: j['emailVerified'] as bool? ?? false,
      );
}

abstract class SessionStore {
  Future<Session?> read();
  Future<void> write(Session session);
  Future<void> clear();
}

class SecureSessionStore implements SessionStore {
  SecureSessionStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage(aOptions: AndroidOptions(encryptedSharedPreferences: true));

  static const _key = 'autocare.session.v1';
  final FlutterSecureStorage _storage;

  @override
  Future<Session?> read() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null) return null;
      return Session.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      await clear();
      return null;
    }
  }

  @override
  Future<void> write(Session session) => _storage.write(key: _key, value: jsonEncode(session.toJson()));

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

/// In-memory store for tests.
class MemorySessionStore implements SessionStore {
  Session? value;
  @override
  Future<Session?> read() async => value;
  @override
  Future<void> write(Session session) async => value = session;
  @override
  Future<void> clear() async => value = null;
}
