import 'dart:convert';
import 'dart:typed_data';

import 'package:autocare_social/app/core_providers.dart';
import 'package:autocare_social/core/config/app_config.dart';
import 'package:autocare_social/core/networking/api_client.dart';
import 'package:autocare_social/core/networking/response_cache.dart';
import 'package:autocare_social/core/security/secure_session_store.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef Handler = ({int status, Object? body}) Function(RequestOptions req);

/// Dio adapter that answers from an in-memory route table: "GET /dashboard" → response.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.routes);
  final Map<String, Handler> routes;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    final key = '${options.method} ${options.uri.path.replaceFirst('/api/v1', '')}';
    final handler = routes[key];
    if (handler == null) {
      return ResponseBody.fromString(jsonEncode({'error': {'code': 'NOT_FOUND', 'message': 'no route $key'}}), 404, headers: {Headers.contentTypeHeader: ['application/json']});
    }
    final r = handler(options);
    return ResponseBody.fromString(jsonEncode(r.body), r.status, headers: {Headers.contentTypeHeader: ['application/json']});
  }

  @override
  void close({bool force = false}) {}
}

class StaticTokens implements TokenProvider {
  @override
  String? get currentUserId => 'u1';
  @override
  Future<String?> idToken({bool forceRefresh = false}) async => 'token';
  @override
  Future<void> onUnauthenticated() async {}
}

ApiClient fakeApi(Map<String, Handler> routes, {FakeAdapter? adapter, ResponseCache? cache}) {
  final dio = Dio(BaseOptions(baseUrl: 'http://test/api/v1'))..httpClientAdapter = adapter ?? FakeAdapter(routes);
  return ApiClient(baseUrl: 'http://test/api/v1', tokens: StaticTokens(), cache: cache ?? MemoryResponseCache(), dio: dio);
}

({int status, Object? body}) ok(Object? data, [Map<String, Object?>? meta]) => (status: 200, body: {'data': data, if (meta != null) 'meta': meta});

const testConfig = AppConfig(environment: 'test', apiBaseUrl: 'http://test/api/v1', authEmulatorHost: 'localhost:9099', firebaseApiKey: 'k');

Future<List<Override>> baseOverrides({Map<String, Handler> routes = const {}, Session? session}) async {
  SharedPreferences.setMockInitialValues({'pref.onboardingDone': true, 'pref.locale': 'tr'});
  final prefs = await SharedPreferences.getInstance();
  final store = MemorySessionStore()..value = session;
  return [
    sharedPreferencesProvider.overrideWithValue(prefs),
    appConfigProvider.overrideWithValue(testConfig),
    sessionStoreProvider.overrideWithValue(store),
    responseCacheProvider.overrideWithValue(MemoryResponseCache()),
    apiClientProvider.overrideWithValue(fakeApi(routes)),
  ];
}

Session fakeSession({bool verified = true}) => Session(uid: 'u1', email: 'u1@example.test', idToken: 'token', refreshToken: 'r', expiresAt: DateTime.now().add(const Duration(hours: 1)), emailVerified: verified);

Map<String, Object?> meJson({String role = 'user', bool verified = true}) => {
      'id': 'u1',
      'email': 'u1@example.test',
      'emailVerified': verified,
      'firstName': 'Ece',
      'lastName': 'Aydın',
      'username': 'ece.aydin',
      'bio': null,
      'photoUrl': null,
      'role': role,
      'status': 'active',
      'activeVehicleId': 'v1',
      'locale': 'tr',
      'timezone': 'Europe/Istanbul',
      'privacy': {'showVehiclesOnProfile': true, 'showMileageInPosts': true},
      'stats': {'posts': 2, 'solved': 1, 'replies': 3, 'helpfulReceived': 5},
      'createdAt': '2025-10-01T00:00:00.000Z',
    };

Map<String, Object?> vehicleJson({int mileage = 28500}) => {
      'id': 'v1',
      'make': 'Volkswagen',
      'model': 'Golf',
      'year': 2018,
      'trim': null,
      'engine': '1.4 TSI',
      'fuelType': 'gasoline',
      'transmission': 'dct',
      'color': 'Mavi',
      'mileage': mileage,
      'mileageUpdatedAt': DateTime.now().toUtc().toIso8601String(),
      'photoUrl': null,
      'plate': '34 ABC 123',
      'notes': null,
      'catalogModelId': null,
    };

Map<String, Object?> reminderJson({String status = 'upcoming', int remainingKm = 700}) => {
      'categoryId': 'sys_engine_oil',
      'category': {'key': 'engine_oil', 'label': {'tr': 'Motor yağı', 'en': 'Engine oil'}, 'icon': 'oil'},
      'planId': 'p1',
      'intervalKm': 10000,
      'intervalMonths': 12,
      'lastService': {'recordId': 'r1', 'date': '2026-01-10T00:00:00.000Z', 'mileage': 20000},
      'estimatedMileageDueDate': null,
      'result': {
        'status': status,
        'triggeredBy': status == 'ok' ? <String>[] : ['mileage'],
        'nextDueMileage': 30000,
        'remainingKm': remainingKm,
        'nextDueDate': '2027-01-10T00:00:00.000Z',
        'remainingDays': 200,
        'progress': 0.93,
        'mileageStatus': status,
        'dateStatus': 'ok',
        'mileageStale': false,
        'warnings': <String>[],
      },
    };
