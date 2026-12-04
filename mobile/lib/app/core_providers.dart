import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config/app_config.dart';
import '../core/networking/api_client.dart';
import '../core/networking/firebase_auth_rest.dart';
import '../core/networking/response_cache.dart';
import '../core/security/secure_session_store.dart';
import '../features/authentication/auth_controller.dart';

/// Overridden in main() with the instance loaded before runApp.
final sharedPreferencesProvider = Provider<SharedPreferences>((_) => throw UnimplementedError('sharedPreferencesProvider not overridden'));

final appConfigProvider = Provider<AppConfig>((_) => AppConfig.fromEnvironment);
final sessionStoreProvider = Provider<SessionStore>((_) => SecureSessionStore());
final responseCacheProvider = Provider<ResponseCache>((_) => FileResponseCache());
final firebaseAuthProvider = Provider<FirebaseAuthRest>((ref) => FirebaseAuthRest(ref.watch(appConfigProvider)));

final apiClientProvider = Provider<ApiClient>((ref) {
  final config = ref.watch(appConfigProvider);
  return ApiClient(
    baseUrl: config.apiBaseUrl,
    tokens: ref.watch(authControllerProvider.notifier),
    cache: ref.watch(responseCacheProvider),
  );
});
