import 'package:autocare_social/core/errors/app_exception.dart';
import 'package:autocare_social/core/localization/l10n.dart';
import 'package:autocare_social/core/networking/response_cache.dart';
import 'package:autocare_social/core/utils/format.dart';
import 'package:autocare_social/core/utils/validators.dart';
import 'package:autocare_social/features/community/data/community_models.dart';
import 'package:autocare_social/features/maintenance/data/maintenance_models.dart';
import 'package:autocare_social/features/maintenance/data/maintenance_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_api.dart';

void main() {
  late AppLocalizations tr;
  setUpAll(() async {
    tr = await AppLocalizations.delegate.load(const Locale('tr'));
  });

  group('Validators (mirror server rules)', () {
    test('email', () {
      final v = Validators(tr);
      expect(v.email(''), tr.validationRequired);
      expect(v.email('not-an-email'), tr.validationEmail);
      expect(v.email('a@b.co'), isNull);
    });
    test('password needs 8 chars, a letter and a digit', () {
      final v = Validators(tr);
      expect(v.password('short1'), tr.validationPasswordShort);
      expect(v.password('onlyletters'), tr.validationPasswordWeak);
      expect(v.password('12345678'), tr.validationPasswordWeak);
      expect(v.password('Şifre1234'), isNull);
    });
    test('username', () {
      final v = Validators(tr);
      expect(v.username('ab'), tr.validationUsername);
      expect(v.username('.dot'), tr.validationUsername);
      expect(v.username('Upper_Case'), isNull); // lower-cased before sending
      expect(v.username('ece.aydin'), isNull);
    });
    test('mileage range', () {
      final v = Validators(tr);
      expect(v.mileage('abc'), tr.validationNumber);
      expect(v.mileage('2000001'), tr.validationMileageRange);
      expect(v.mileage('28.500'), isNull);
      expect(v.mileage('', optional: true), isNull);
    });
  });

  group('formatting', () {
    test('Turkish and English thousand separators', () {
      expect(formatKm(28500, 'tr'), '28.500');
      expect(formatKm(28500, 'en'), '28,500');
    });
    test('loose number parsing', () {
      expect(parseIntLoose('28.500'), 28500);
      expect(parseIntLoose('28 500'), 28500);
      expect(parseDecimal('1.250,50'), 1250.5);
      expect(parseDecimal('1250.50'), 1250.5);
      expect(parseDecimal(''), isNull);
    });
    test('iso day', () => expect(isoDay(DateTime(2026, 3, 7)), '2026-03-07'));
  });

  group('describeError never leaks raw text', () {
    test('maps detail codes to localised sentences', () {
      expect(describeError(tr, const AppException(AppErrorKind.conflict, fields: [FieldError('body.mileage', 'MILEAGE_DECREASE:28500')])), tr.errorMileageDecrease('28500'));
      expect(describeError(tr, const AppException(AppErrorKind.conflict, fields: [FieldError('body', 'DUPLICATE_RECORD')])), tr.errorDuplicateRecord);
      expect(describeError(tr, const AppException(AppErrorKind.network)), tr.errorNetwork);
      expect(describeError(tr, Exception('stack trace here')), tr.errorUnknown);
    });
  });

  group('models', () {
    test('reminder summary parsing and helpers', () {
      final s = ReminderSummary.fromJson({
        'vehicleId': 'v1',
        'reminders': [reminderJson(status: 'overdue', remainingKm: -500), reminderJson(status: 'ok')],
        'score': {'score': 50, 'counts': {'ok': 1, 'overdue': 1}, 'considered': 2, 'weights': {'ok': 1, 'upcoming': 0.8, 'due': 0.4, 'overdue': 0}},
        'mileageStale': false,
        'averageDailyKm': 42.5,
      });
      expect(s.overdue, hasLength(1));
      expect(s.next!.result.status, ReminderStatus.overdue);
      expect(s.score.counts[ReminderStatus.ok], 1);
      expect(s.reminders.first.label.of('en'), 'Engine oil');
    });
    test('post parsing with viewer state', () {
      final p = Post.fromJson({
        'id': 'p1',
        'author': {'uid': 'u2', 'username': 'mert', 'displayName': 'Mert K.', 'photoUrl': null},
        'vehicle': {'make': 'Renault', 'model': 'Clio', 'year': 2019, 'engine': '1.5 dCi', 'fuelType': 'diesel', 'transmission': 'manual'},
        'type': 'issue',
        'title': 'Soğuk motorda ses',
        'body': '...',
        'symptomCategory': 'engine',
        'tags': ['cold_start_noise'],
        'conditions': ['cold_start'],
        'mileage': null,
        'photos': [],
        'status': 'solved',
        'counts': {'replies': 2, 'helpful': 4, 'saves': 1},
        'isDemo': true,
        'createdAt': '2026-06-01T00:00:00.000Z',
        'lastActivityAt': '2026-06-02T00:00:00.000Z',
        'viewer': {'helpful': true, 'saved': false, 'isOwner': false},
      });
      expect(p.isSolved, isTrue);
      expect(p.viewerHelpful, isTrue);
      expect(p.vehicle.label, 'Renault Clio · 2019');
      expect(p.copyWith(helpful: 5).helpful, 5);
    });
  });

  group('ApiClient', () {
    test('unwraps the envelope and exposes meta', () async {
      final api = fakeApi({'GET /vehicles': (_) => ok([vehicleJson()], {'activeVehicleId': 'v1'})});
      final r = await api.get('/vehicles');
      expect((r.data as List).length, 1);
      expect(r.meta['activeVehicleId'], 'v1');
      expect(r.fromCache, isFalse);
    });

    test('maps server errors with field details', () async {
      final api = fakeApi({
        'POST /vehicles/v1/mileage': (_) => (status: 409, body: {'error': {'code': 'CONFLICT', 'message': 'x', 'details': [{'field': 'body.mileage', 'message': 'MILEAGE_DECREASE:28500'}]}}),
      });
      await expectLater(
        api.post('/vehicles/v1/mileage', {'mileage': 1}),
        throwsA(isA<AppException>().having((e) => e.kind, 'kind', AppErrorKind.conflict).having((e) => e.detailFor('mileage'), 'detail', 'MILEAGE_DECREASE:28500')),
      );
    });

    test('serves the cached response when offline', () async {
      final cache = MemoryResponseCache();
      var offline = false;
      final api = fakeApi({
        'GET /dashboard': (req) {
          if (offline) throw DioException.connectionError(requestOptions: req, reason: 'offline');
          return ok({'vehicleCount': 1});
        },
      }, cache: cache);
      await api.get('/dashboard');
      offline = true;
      final r = await api.get('/dashboard');
      expect(r.fromCache, isTrue);
      expect((r.data as Map)['vehicleCount'], 1);
    });

    test('collapses duplicate in-flight GET requests', () async {
      final adapter = FakeAdapter({'GET /tags': (_) => ok({'categories': [], 'tags': [], 'conditions': []})});
      final api = fakeApi(const {}, adapter: adapter);
      await Future.wait([api.get('/tags'), api.get('/tags'), api.get('/tags')]);
      expect(adapter.requests.where((r) => r.path == '/tags'), hasLength(1));
    });
  });
}
