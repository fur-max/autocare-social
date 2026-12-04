// End-to-end UI test on a real device/emulator against the local stack
// (API on :8081 + Firebase Auth/Firestore emulators, demo data seeded).
//
//   cd backend && npm run seed -- --reset && npm run dev
//   cd mobile && flutter test integration_test/app_test.dart
//
// Uses the synthetic demo account; the device must reach the host at 10.0.2.2.
import 'package:autocare_social/app/app.dart';
import 'package:autocare_social/app/core_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('demo user signs in, sees the home control centre, opens garage, community and similar issues', (tester) async {
    await initializeDateFormatting();
    SharedPreferences.setMockInitialValues({'pref.onboardingDone': true, 'pref.locale': 'tr'});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)], child: const AutoCareApp()));
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // Sign in (if a previous run left a session, we are already home).
    if (find.byKey(const Key('login-email')).evaluate().isNotEmpty) {
      await tester.enterText(find.byKey(const Key('login-email')), 'ece@demo.autocare.dev');
      await tester.enterText(find.byType(TextFormField).at(1), 'AutoCare-Demo-2026');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    }

    expect(find.text('Golf'), findsWidgets);
    expect(find.text('Bakım takibi'), findsOneWidget);

    await tester.tap(find.text('Garajım').last);
    await tester.pumpAndSettle(const Duration(seconds: 3));
    expect(find.text('Volkswagen Golf'), findsOneWidget);

    await tester.tap(find.text('Topluluk').last);
    await tester.pumpAndSettle(const Duration(seconds: 3));
    expect(find.text('DSG şanzıman 1-2 geçişinde silkeleme'), findsOneWidget);

    await tester.tap(find.text('Tümü').first);
    await tester.pumpAndSettle(const Duration(seconds: 3));
    await tester.tap(find.text('Fren yaparken direksiyonda titreşim'));
    await tester.pumpAndSettle(const Duration(seconds: 3));
    expect(find.text('Benzer sorunlar'), findsWidgets);
  });
}
