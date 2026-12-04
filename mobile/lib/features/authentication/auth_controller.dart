import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/core_providers.dart';
import '../../core/errors/app_exception.dart';
import '../../core/networking/api_client.dart';
import '../../core/security/secure_session_store.dart';
import '../../core/utils/json.dart';
import '../profile/data/user_profile.dart';

enum AuthStatus { loading, signedOut, needsProfile, signedIn }

class AuthState {
  const AuthState(this.status, {this.session, this.profile, this.offline = false});
  final AuthStatus status;
  final Session? session;
  final UserProfile? profile;
  /// True when the profile could not be refreshed because the device is offline.
  final bool offline;

  bool get emailVerified => profile?.emailVerified ?? session?.emailVerified ?? false;
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);

/// Owns the Firebase session and the AutoCare profile. Implements [TokenProvider] for the
/// API client: tokens are refreshed transparently, and a refused refresh signs the user out.
class AuthController extends Notifier<AuthState> implements TokenProvider {
  Completer<Session>? _refreshing;

  SessionStore get _store => ref.read(sessionStoreProvider);

  @override
  AuthState build() {
    Future.microtask(_restore);
    return const AuthState(AuthStatus.loading);
  }

  Future<void> _restore() async {
    final s = await _store.read();
    if (s == null) {
      state = const AuthState(AuthStatus.signedOut);
      return;
    }
    state = AuthState(AuthStatus.loading, session: s);
    await _loadProfile(s);
  }

  Future<void> _loadProfile(Session s) async {
    try {
      final res = await ref.read(apiClientProvider).get('/users/me', useCache: true);
      state = AuthState(AuthStatus.signedIn, session: state.session ?? s, profile: UserProfile.fromJson(asJson(res.data)), offline: res.fromCache);
    } on AppException catch (e) {
      if (e.kind == AppErrorKind.profileRequired) {
        state = AuthState(AuthStatus.needsProfile, session: state.session ?? s);
      } else if (e.kind == AppErrorKind.unauthenticated) {
        await signOut();
      } else {
        // Offline without cache: keep the session; screens show their own offline states.
        state = AuthState(AuthStatus.signedIn, session: state.session ?? s, offline: true);
      }
    }
  }

  Future<void> refreshProfile() async {
    final s = state.session;
    if (s != null) await _loadProfile(s);
  }

  void setProfile(UserProfile p) => state = AuthState(AuthStatus.signedIn, session: state.session, profile: p);

  // ---------------------------------------------------------------- flows
  Future<void> signIn(String email, String password) async {
    final s = await ref.read(firebaseAuthProvider).signIn(email.trim(), password);
    await _store.write(s);
    state = AuthState(AuthStatus.loading, session: s);
    await _loadProfile(s);
  }

  /// Creates the Firebase account, sends the verification e-mail and the AutoCare profile.
  Future<void> register({required String email, required String password, required Json profile}) async {
    final auth = ref.read(firebaseAuthProvider);
    final s = await auth.signUp(email.trim(), password);
    await _store.write(s);
    state = AuthState(AuthStatus.needsProfile, session: s);
    unawaited(auth.sendEmailVerification(s.idToken).catchError((_) {}));
    await createProfile(profile);
  }

  Future<void> createProfile(Json profile) async {
    final res = await ref.read(apiClientProvider).post('/users/me', profile);
    state = AuthState(AuthStatus.signedIn, session: state.session, profile: UserProfile.fromJson(asJson(res.data)));
  }

  Future<void> sendPasswordReset(String email) => ref.read(firebaseAuthProvider).sendPasswordReset(email.trim());

  Future<void> resendVerification() async {
    final t = await idToken();
    if (t != null) await ref.read(firebaseAuthProvider).sendEmailVerification(t);
  }

  /// Refreshes the token so a fresh `email_verified` claim reaches the API, then reloads.
  Future<bool> checkEmailVerified() async {
    await idToken(forceRefresh: true);
    await refreshProfile();
    return state.emailVerified;
  }

  Future<void> changePassword(String currentPassword, String newPassword) async {
    final s = state.session;
    if (s == null) throw const AppException(AppErrorKind.unauthenticated);
    final auth = ref.read(firebaseAuthProvider);
    // Re-authenticate first: proves the user knows the current password.
    final fresh = await auth.signIn(s.email, currentPassword);
    final updated = await auth.changePassword(fresh, newPassword);
    await _store.write(updated);
    state = AuthState(state.status, session: updated, profile: state.profile);
  }

  Future<void> signOut() async {
    final uid = state.session?.uid;
    await _store.clear();
    if (uid != null) await ref.read(responseCacheProvider).clearUser(uid);
    state = const AuthState(AuthStatus.signedOut);
  }

  Future<void> deleteAccount() async {
    await ref.read(apiClientProvider).delete('/users/me', {'confirm': 'DELETE'});
    await signOut();
  }

  // ---------------------------------------------------------------- TokenProvider
  @override
  String? get currentUserId => state.session?.uid;

  @override
  Future<String?> idToken({bool forceRefresh = false}) async {
    final s = state.session;
    if (s == null) return null;
    if (!forceRefresh && !s.isExpiringSoon) return s.idToken;
    if (_refreshing != null) return (await _refreshing!.future).idToken;
    final c = _refreshing = Completer<Session>();
    c.future.ignore();
    try {
      final fresh = await ref.read(firebaseAuthProvider).refresh(s);
      await _store.write(fresh);
      state = AuthState(state.status, session: fresh, profile: state.profile, offline: state.offline);
      c.complete(fresh);
      return fresh.idToken;
    } on AppException catch (e) {
      c.completeError(e);
      if (e.kind == AppErrorKind.unauthenticated) await signOut();
      if (e.kind == AppErrorKind.network) return s.idToken; // let the request fail as offline
      return null;
    } finally {
      _refreshing = null;
    }
  }

  @override
  Future<void> onUnauthenticated() async {
    if (state.status != AuthStatus.signedOut) await signOut();
  }
}
