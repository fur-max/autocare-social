import 'package:autocare_social/app/app.dart';
import 'package:autocare_social/app/core_providers.dart';
import 'package:autocare_social/app/preferences.dart';
import 'package:autocare_social/core/localization/l10n.dart';
import 'package:autocare_social/core/theme/app_colors.dart';
import 'package:autocare_social/core/theme/app_theme.dart';
import 'package:autocare_social/core/widgets/states.dart';
import 'package:autocare_social/features/authentication/auth_controller.dart';
import 'package:autocare_social/features/maintenance/data/maintenance_models.dart';
import 'package:autocare_social/features/reminders/reminder_widgets.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:autocare_social/core/networking/firebase_auth_rest.dart';
import 'package:dio/dio.dart';

import 'helpers/fake_api.dart';

Widget _wrap(Widget child, {ThemeData? theme}) => MaterialApp(
      theme: theme ?? AppTheme.light(),
      locale: const Locale('tr'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
      home: Scaffold(body: child),
    );

Map<String, Handler> _signedInRoutes({Map<String, Object?>? dashboard}) => {
      'GET /users/me': (_) => ok(meJson()),
      'GET /dashboard': (_) => ok(dashboard ??
          {
            'user': {'firstName': 'Ece', 'username': 'ece.aydin', 'photoUrl': null},
            'vehicleCount': 1,
            'activeVehicle': vehicleJson(),
            'reminders': {
              'vehicleId': 'v1',
              'reminders': [reminderJson(status: 'upcoming', remainingKm: 700)],
              'score': {'score': 80, 'counts': {'upcoming': 1}, 'considered': 1, 'weights': {'ok': 1, 'upcoming': 0.8, 'due': 0.4, 'overdue': 0}},
              'mileageStale': false,
              'averageDailyKm': null,
            },
            'recentRecords': [],
            'relevantPosts': [],
            'unreadNotifications': 2,
          }),
      'GET /notifications/unread-count': (_) => ok({'count': 2}),
      'GET /maintenance/categories': (_) => ok([]),
      'GET /tags': (_) => ok({'categories': [], 'tags': [], 'conditions': []}),
    };

void main() {
  group('design system', () {
    test('both themes expose the semantic colour tokens', () {
      expect(AppTheme.dark().extension<AppColors>()!.background, const Color(0xFF0B0F14));
      expect(AppTheme.dark().extension<AppColors>()!.brand, const Color(0xFF3B82F6));
      expect(AppTheme.light().extension<AppColors>()!.background, isNot(const Color(0xFF0B0F14)));
      expect(AppTheme.light().useMaterial3, isTrue);
    });
  });

  group('reusable widgets', () {
    testWidgets('ReminderTile shows status and remaining distance', (tester) async {
      final r = Reminder.fromJson(reminderJson(status: 'upcoming', remainingKm: 700));
      await tester.pumpWidget(_wrap(ReminderTile(reminder: r)));
      await tester.pumpAndSettle();
      expect(find.text('Motor yağı'), findsOneWidget);
      expect(find.text('Yaklaşıyor'), findsOneWidget);
      expect(find.textContaining('700 km kaldı'), findsOneWidget);
    });

    testWidgets('ErrorState offers a working retry', (tester) async {
      var retried = 0;
      await tester.pumpWidget(_wrap(ErrorState(error: Exception('x'), onRetry: () => retried++)));
      await tester.tap(find.text('Tekrar dene'));
      expect(retried, 1);
    });
  });

  group('app flows', () {
    testWidgets('first launch shows onboarding; skip leads to login and is remembered', (tester) async {
      final overrides = await baseOverrides();
      final container = ProviderContainer(overrides: overrides);
      await container.read(preferencesProvider.notifier).setLocale(const Locale('tr'));
      // Reset onboarding flag for this test.
      await container.read(preferencesProvider.notifier).completeOnboarding();
      container.dispose();

      final fresh = await baseOverrides();
      final c2 = ProviderContainer(overrides: fresh);
      // Simulate first launch.
      await c2.read(sharedPreferencesProvider).setBool('pref.onboardingDone', false);
      c2.invalidate(preferencesProvider);
      await tester.pumpWidget(UncontrolledProviderScope(container: c2, child: const AutoCareApp()));
      await tester.pumpAndSettle();
      expect(find.text('Aracının tüm bakım geçmişi cebinde.'), findsOneWidget);
      await tester.tap(find.text('Atla'));
      await tester.pumpAndSettle();
      expect(find.text('Tekrar hoş geldin'), findsOneWidget);
      expect(c2.read(preferencesProvider).onboardingDone, isTrue);
    });

    testWidgets('login form validates before calling Firebase', (tester) async {
      final overrides = await baseOverrides();
      await tester.pumpWidget(ProviderScope(overrides: overrides, child: const AutoCareApp()));
      await tester.pumpAndSettle();
      expect(find.text('Tekrar hoş geldin'), findsOneWidget);
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();
      expect(find.text('Bu alan zorunlu.'), findsWidgets);
      await tester.enterText(find.byKey(const Key('login-email')), 'not-an-email');
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();
      expect(find.text('Geçerli bir e-posta adresi gir.'), findsOneWidget);
    });

    testWidgets('a stored session restores into the home control centre', (tester) async {
      final overrides = await baseOverrides(routes: _signedInRoutes(), session: fakeSession());
      await tester.pumpWidget(ProviderScope(overrides: overrides, child: const AutoCareApp()));
      await tester.pumpAndSettle();
      expect(find.text('Golf'), findsOneWidget);
      expect(find.text('28.500'), findsOneWidget);
      expect(find.text('80'), findsOneWidget); // tracking score
      expect(find.text('Motor yağı'), findsOneWidget);
      expect(find.text('Bakım takibi'), findsOneWidget);
      // Bottom navigation exists with all five tabs.
      for (final label in ['Ana Sayfa', 'Garajım', 'Topluluk', 'Bildirimler', 'Profil']) {
        expect(find.text(label), findsWidgets);
      }
    });

    testWidgets('tracking score explains that it is not a health score', (tester) async {
      final overrides = await baseOverrides(routes: _signedInRoutes(), session: fakeSession());
      await tester.pumpWidget(ProviderScope(overrides: overrides, child: const AutoCareApp()));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Bakım takibi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bakım takibi'));
      await tester.pumpAndSettle();
      expect(find.text('Bakım takip puanı nasıl hesaplanır?'), findsOneWidget);
      expect(find.textContaining('mekanik sağlığını'), findsOneWidget);
    });

    testWidgets('empty garage shows the add-vehicle call to action', (tester) async {
      final overrides = await baseOverrides(
        routes: _signedInRoutes(dashboard: {'user': {'firstName': 'Ece'}, 'vehicleCount': 0, 'activeVehicle': null, 'reminders': null, 'recentRecords': [], 'relevantPosts': [], 'unreadNotifications': 0}),
        session: fakeSession(),
      );
      await tester.pumpWidget(ProviderScope(overrides: overrides, child: const AutoCareApp()));
      await tester.pumpAndSettle();
      expect(find.text('Garajın seni bekliyor'), findsOneWidget);
      expect(find.text('İlk aracını ekle'), findsOneWidget);
    });

    testWidgets('profile required after sign-up routes to profile setup', (tester) async {
      final overrides = await baseOverrides(
        routes: {'GET /users/me': (_) => (status: 409, body: {'error': {'code': 'PROFILE_REQUIRED', 'message': 'x'}})},
        session: fakeSession(),
      );
      await tester.pumpWidget(ProviderScope(overrides: overrides, child: const AutoCareApp()));
      await tester.pumpAndSettle();
      expect(find.text('Profilini tamamla'), findsOneWidget);
    });

    testWidgets('registration creates the account and profile, then shows e-mail verification', (tester) async {
      // Unsigned test token whose payload says email_verified=false.
      const token = 'eyJhbGciOiJub25lIn0.eyJlbWFpbF92ZXJpZmllZCI6ZmFsc2V9.x';
      final authAdapter = FakeAdapter({
        'POST /identitytoolkit.googleapis.com/v1/accounts:signUp': (_) => (status: 200, body: {'idToken': token, 'refreshToken': 'r', 'localId': 'u1', 'email': 'yeni@example.test', 'expiresIn': '3600'}),
        'POST /identitytoolkit.googleapis.com/v1/accounts:sendOobCode': (_) => (status: 200, body: {'email': 'yeni@example.test'}),
      });
      var profileBody = <String, dynamic>{};
      final overrides = await baseOverrides(routes: {
        'POST /users/me': (req) {
          profileBody = Map<String, dynamic>.from(req.data as Map);
          return (status: 201, body: {'data': meJson(verified: false)});
        },
      });
      overrides.add(firebaseAuthProvider.overrideWithValue(FirebaseAuthRest(testConfig, dio: Dio()..httpClientAdapter = authAdapter)));
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(overrides: overrides, child: const AutoCareApp()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hesap oluştur'));
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Yeni');
      await tester.enterText(fields.at(1), 'Kullanıcı');
      await tester.enterText(fields.at(2), 'yeni_kullanici');
      await tester.enterText(fields.at(3), 'yeni@example.test');
      await tester.enterText(fields.at(4), 'Sifre1234');
      await tester.enterText(fields.at(5), 'Sifre1234');
      for (final cb in find.byType(Checkbox).evaluate().toList()) {
        await tester.tap(find.byWidget(cb.widget));
      }
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.widgetWithText(FilledButton, 'Hesap oluştur'));
      await tester.tap(find.widgetWithText(FilledButton, 'Hesap oluştur'));
      await tester.pumpAndSettle();
      expect(profileBody['username'], 'yeni_kullanici');
      expect(profileBody['acceptTerms'], true);
      expect(profileBody.containsKey('password'), isFalse); // password goes only to Firebase Auth
      expect(find.text('E-postanı doğrula'), findsOneWidget);
      expect(authAdapter.requests.any((r) => r.uri.path.endsWith('accounts:sendOobCode')), isTrue);
    });

    testWidgets('dark theme preference is applied and persisted', (tester) async {
      final overrides = await baseOverrides(routes: _signedInRoutes(), session: fakeSession());
      final container = ProviderContainer(overrides: overrides);
      await container.read(preferencesProvider.notifier).setTheme(ThemeMode.dark);
      await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const AutoCareApp()));
      await tester.pumpAndSettle();
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.dark);
      expect(container.read(sharedPreferencesProvider).getString('pref.theme'), 'dark');
      expect(container.read(authControllerProvider).status, AuthStatus.signedIn);
    });
  });
}
