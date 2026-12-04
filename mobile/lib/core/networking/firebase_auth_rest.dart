import 'dart:convert';

import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../errors/app_exception.dart';
import '../security/secure_session_store.dart';

/// Firebase Authentication through its public REST API (Identity Toolkit / Secure Token).
///
/// Using the REST API keeps the client free of native Firebase SDK setup while talking to
/// exactly the same service (or its emulator). Passwords go straight to Firebase over TLS in
/// production; the AutoCare API never receives or stores them.
class FirebaseAuthRest {
  FirebaseAuthRest(this.config, {Dio? dio}) : _dio = dio ?? Dio(BaseOptions(connectTimeout: const Duration(seconds: 15), receiveTimeout: const Duration(seconds: 20)));

  final AppConfig config;
  final Dio _dio;

  String _u(String method) => '${config.identityToolkitBase}/accounts:$method?key=${config.firebaseApiKey}';

  Future<Map<String, dynamic>> _post(String url, Map<String, Object?> body) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(url, data: body);
      return res.data ?? const {};
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  AppException _map(DioException e) {
    if (e.type == DioExceptionType.connectionError || e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.receiveTimeout) {
      return const AppException(AppErrorKind.network);
    }
    final data = e.response?.data;
    String message = '';
    if (data is Map && data['error'] is Map) message = ((data['error'] as Map)['message'] ?? '').toString();
    final code = message.split(' ').first;
    final kind = switch (code) {
      'EMAIL_EXISTS' => AppErrorKind.emailExists,
      'INVALID_LOGIN_CREDENTIALS' || 'INVALID_PASSWORD' || 'EMAIL_NOT_FOUND' || 'INVALID_EMAIL' => AppErrorKind.invalidCredentials,
      'WEAK_PASSWORD' => AppErrorKind.weakPassword,
      'TOO_MANY_ATTEMPTS_TRY_LATER' => AppErrorKind.tooManyAttempts,
      'USER_DISABLED' => AppErrorKind.userDisabled,
      'TOKEN_EXPIRED' || 'INVALID_REFRESH_TOKEN' || 'USER_NOT_FOUND' || 'INVALID_ID_TOKEN' => AppErrorKind.unauthenticated,
      _ => AppErrorKind.unknown,
    };
    return AppException(kind, code: code, statusCode: e.response?.statusCode);
  }

  Session _sessionFrom(Map<String, dynamic> j, {required bool emailVerified}) {
    final idToken = j['idToken'] as String;
    return Session(
      uid: j['localId'] as String,
      email: (j['email'] as String?) ?? '',
      idToken: idToken,
      refreshToken: j['refreshToken'] as String,
      expiresAt: DateTime.now().add(Duration(seconds: int.tryParse('${j['expiresIn']}') ?? 3600)),
      emailVerified: emailVerified,
    );
  }

  Future<Session> signUp(String email, String password) async {
    final j = await _post(_u('signUp'), {'email': email, 'password': password, 'returnSecureToken': true});
    return _sessionFrom(j, emailVerified: false);
  }

  Future<Session> signIn(String email, String password) async {
    final j = await _post(_u('signInWithPassword'), {'email': email, 'password': password, 'returnSecureToken': true});
    return _sessionFrom(j, emailVerified: _claimEmailVerified(j['idToken'] as String));
  }

  Future<Session> refresh(Session s) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '${config.secureTokenBase}/token?key=${config.firebaseApiKey}',
        data: {'grant_type': 'refresh_token', 'refresh_token': s.refreshToken},
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );
      final j = res.data!;
      final idToken = j['id_token'] as String;
      return s.copyWith(
        idToken: idToken,
        refreshToken: j['refresh_token'] as String,
        expiresAt: DateTime.now().add(Duration(seconds: int.tryParse('${j['expires_in']}') ?? 3600)),
        emailVerified: _claimEmailVerified(idToken),
      );
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<void> sendPasswordReset(String email) => _post(_u('sendOobCode'), {'requestType': 'PASSWORD_RESET', 'email': email});

  Future<void> sendEmailVerification(String idToken) => _post(_u('sendOobCode'), {'requestType': 'VERIFY_EMAIL', 'idToken': idToken});

  Future<Session> changePassword(Session s, String newPassword) async {
    final j = await _post(_u('update'), {'idToken': s.idToken, 'password': newPassword, 'returnSecureToken': true});
    return s.copyWith(
      idToken: j['idToken'] as String,
      refreshToken: j['refreshToken'] as String,
      expiresAt: DateTime.now().add(Duration(seconds: int.tryParse('${j['expiresIn']}') ?? 3600)),
    );
  }

  /// Reads `email_verified` from the token payload (display purposes only — the API verifies
  /// the signature server-side).
  static bool _claimEmailVerified(String idToken) {
    try {
      final parts = idToken.split('.');
      if (parts.length < 2) return false;
      final payload = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
      return (jsonDecode(payload) as Map<String, dynamic>)['email_verified'] == true;
    } catch (_) {
      return false;
    }
  }
}
