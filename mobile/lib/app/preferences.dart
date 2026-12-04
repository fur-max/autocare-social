import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core_providers.dart';

/// Device-level preferences persisted in SharedPreferences (not sensitive).
class AppPreferences {
  const AppPreferences({required this.themeMode, required this.locale, required this.onboardingDone});
  final ThemeMode themeMode;
  final Locale? locale;
  final bool onboardingDone;
}

final preferencesProvider = NotifierProvider<PreferencesController, AppPreferences>(PreferencesController.new);

class PreferencesController extends Notifier<AppPreferences> {
  static const _theme = 'pref.theme';
  static const _locale = 'pref.locale';
  static const _onboarding = 'pref.onboardingDone';

  @override
  AppPreferences build() {
    final p = ref.watch(sharedPreferencesProvider);
    final theme = switch (p.getString(_theme)) { 'light' => ThemeMode.light, 'dark' => ThemeMode.dark, _ => ThemeMode.system };
    final code = p.getString(_locale);
    return AppPreferences(themeMode: theme, locale: code == null ? null : Locale(code), onboardingDone: p.getBool(_onboarding) ?? false);
  }

  Future<void> setTheme(ThemeMode mode) async {
    await ref.read(sharedPreferencesProvider).setString(_theme, mode.name);
    state = AppPreferences(themeMode: mode, locale: state.locale, onboardingDone: state.onboardingDone);
  }

  Future<void> setLocale(Locale? locale) async {
    final p = ref.read(sharedPreferencesProvider);
    if (locale == null) {
      await p.remove(_locale);
    } else {
      await p.setString(_locale, locale.languageCode);
    }
    state = AppPreferences(themeMode: state.themeMode, locale: locale, onboardingDone: state.onboardingDone);
  }

  Future<void> completeOnboarding() async {
    await ref.read(sharedPreferencesProvider).setBool(_onboarding, true);
    state = AppPreferences(themeMode: state.themeMode, locale: state.locale, onboardingDone: true);
  }
}
