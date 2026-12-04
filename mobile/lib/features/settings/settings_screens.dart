import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/core_providers.dart';
import '../../app/preferences.dart';
import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/surfaces.dart';
import '../authentication/auth_controller.dart';
import '../notifications/data/notification_models.dart';
import '../notifications/data/notifications_repository.dart';
import '../profile/data/profile_repository.dart';

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.fromLTRB(Space.xs, Space.lg, 0, Space.xs), child: Text(title.toUpperCase(), style: context.text.labelSmall?.copyWith(color: context.colors.textTertiary))),
        Panel(padding: const EdgeInsets.symmetric(vertical: Space.xxs), child: Column(children: children)),
      ]);
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final prefs = ref.watch(preferencesProvider);
    final ctrl = ref.read(preferencesProvider.notifier);
    Widget nav(IconData icon, String label, String route, {Color? color}) => ListTile(
          leading: Icon(icon, color: color),
          title: Text(label, style: color == null ? null : TextStyle(color: color)),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => context.push(route),
        );
    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: ListView(padding: const EdgeInsets.fromLTRB(Space.gutter, 0, Space.gutter, Space.xxxl), children: [
        _Group(title: l.settingsAppearance, children: [
          Padding(
            padding: const EdgeInsets.all(Space.md),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.settingsTheme, style: context.text.titleSmall),
              const SizedBox(height: Space.sm),
              SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: ThemeMode.system, label: Text(l.settingsThemeSystem), icon: const Icon(Icons.brightness_auto_rounded)),
                  ButtonSegment(value: ThemeMode.light, label: Text(l.settingsThemeLight), icon: const Icon(Icons.light_mode_outlined)),
                  ButtonSegment(value: ThemeMode.dark, label: Text(l.settingsThemeDark), icon: const Icon(Icons.dark_mode_outlined)),
                ],
                selected: {prefs.themeMode},
                onSelectionChanged: (s) => ctrl.setTheme(s.first),
              ),
              const SizedBox(height: Space.lg),
              Text(l.settingsLanguage, style: context.text.titleSmall),
              const SizedBox(height: Space.sm),
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: 'system', label: Text(l.settingsThemeSystem)),
                  const ButtonSegment(value: 'tr', label: Text('Türkçe')),
                  const ButtonSegment(value: 'en', label: Text('English')),
                ],
                selected: {prefs.locale?.languageCode ?? 'system'},
                onSelectionChanged: (s) async {
                  final code = s.first;
                  await ctrl.setLocale(code == 'system' ? null : Locale(code));
                  if (code != 'system') {
                    // Keep the server-side locale in sync for push texts.
                    ref.read(profileRepositoryProvider).update({'locale': code}).ignore();
                  }
                },
              ),
            ]),
          ),
        ]),
        _Group(title: l.settingsAccount, children: [
          nav(Icons.notifications_active_outlined, l.settingsNotifications, '/profile/settings/notifications'),
          nav(Icons.privacy_tip_outlined, l.settingsPrivacy, '/profile/settings/privacy'),
          nav(Icons.password_rounded, l.settingsChangePassword, '/profile/settings/password'),
          nav(Icons.person_remove_outlined, l.settingsDeleteAccount, '/profile/settings/delete', color: c.danger),
        ]),
        _Group(title: l.settingsAbout, children: [
          nav(Icons.help_outline_rounded, l.settingsHelp, '/profile/settings/help'),
          nav(Icons.description_outlined, l.settingsTerms, '/legal/terms'),
          nav(Icons.policy_outlined, l.settingsPrivacyNotice, '/legal/privacy'),
          nav(Icons.info_outline_rounded, l.settingsAbout, '/profile/settings/about'),
        ]),
      ]),
    );
  }
}

class NotificationPrefsScreen extends ConsumerStatefulWidget {
  const NotificationPrefsScreen({super.key});
  @override
  ConsumerState<NotificationPrefsScreen> createState() => _NotificationPrefsScreenState();
}

class _NotificationPrefsScreenState extends ConsumerState<NotificationPrefsScreen> {
  NotificationPrefs? _local;

  Future<void> _update(Map<String, Object?> patch) async {
    try {
      final next = await ref.read(notificationsRepositoryProvider).updatePrefs(patch);
      setState(() => _local = next);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final prefs = ref.watch(notificationPrefsProvider);
    String hour(int? h) => h == null ? '—' : '${h.toString().padLeft(2, '0')}:00';
    return Scaffold(
      appBar: AppBar(title: Text(l.settingsNotifications)),
      body: AsyncBody<NotificationPrefs>(
        value: prefs,
        onRetry: () => ref.invalidate(notificationPrefsProvider),
        data: (server) {
          final p = _local ?? server;
          Widget sw(String title, String? sub, bool value, String key) => SwitchListTile(
                title: Text(title),
                subtitle: sub == null ? null : Text(sub),
                value: value,
                onChanged: (v) => _update({key: v}),
              );
          return ListView(padding: const EdgeInsets.fromLTRB(Space.gutter, 0, Space.gutter, Space.xxxl), children: [
            _Group(title: l.notificationsTitle, children: [
              sw(l.prefsMaintenance, l.prefsMaintenanceSub, p.maintenance, 'maintenance'),
              sw(l.prefsMileage, l.prefsMileageSub, p.mileageReminder, 'mileageReminder'),
              sw(l.prefsReplies, null, p.replies, 'replies'),
              sw(l.prefsSaved, l.prefsSavedSub, p.savedPosts, 'savedPosts'),
              sw(l.prefsSecurity, null, p.security, 'security'),
            ]),
            _Group(title: l.prefsPush, children: [
              sw(l.prefsPush, l.prefsPushSub, p.pushEnabled, 'pushEnabled'),
              ListTile(
                title: Text(l.prefsQuietHours),
                subtitle: Text(l.prefsQuietHoursSub(hour(p.quietHoursStart), hour(p.quietHoursEnd))),
                trailing: const Icon(Icons.schedule_rounded),
                onTap: () async {
                  final start = await showTimePicker(context: context, initialTime: TimeOfDay(hour: p.quietHoursStart ?? 22, minute: 0), helpText: l.prefsQuietHours);
                  if (start == null || !context.mounted) return;
                  final end = await showTimePicker(context: context, initialTime: TimeOfDay(hour: p.quietHoursEnd ?? 8, minute: 0), helpText: l.prefsQuietHours);
                  if (end == null) return;
                  await _update({'quietHoursStart': start.hour, 'quietHoursEnd': end.hour});
                },
              ),
            ]),
            const SizedBox(height: Space.md),
            Text(l.prefsPushNotConfigured, style: context.text.bodySmall?.copyWith(color: c.textTertiary)),
          ]);
        },
      ),
    );
  }
}

class PrivacySettingsScreen extends ConsumerWidget {
  const PrivacySettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = ref.watch(authControllerProvider).profile;
    Future<void> update(Map<String, Object?> privacy) async {
      try {
        final updated = await ref.read(profileRepositoryProvider).update({'privacy': privacy});
        ref.read(authControllerProvider.notifier).setProfile(updated);
      } catch (e) {
        if (context.mounted) showError(context, e);
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.settingsPrivacy)),
      body: p == null
          ? const SkeletonList(count: 2)
          : ListView(padding: const EdgeInsets.fromLTRB(Space.gutter, 0, Space.gutter, Space.xxxl), children: [
              _Group(title: l.profilePublicInfo, children: [
                SwitchListTile(title: Text(l.privacyShowVehicles), subtitle: Text(l.privacyShowVehiclesSub), value: p.showVehiclesOnProfile, onChanged: (v) => update({'showVehiclesOnProfile': v})),
                SwitchListTile(title: Text(l.privacyShowMileage), subtitle: Text(l.privacyShowMileageSub), value: p.showMileageInPosts, onChanged: (v) => update({'showMileageInPosts': v})),
              ]),
              const SizedBox(height: Space.lg),
              Panel(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.privacyDataTitle, style: context.text.titleSmall),
                  const SizedBox(height: Space.xs),
                  Text(l.privacyDataBody, style: context.text.bodyMedium?.copyWith(color: context.colors.textSecondary)),
                ]),
              ),
            ]),
    );
  }
}

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});
  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _repeat = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_current, _next, _repeat]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref.read(authControllerProvider.notifier).changePassword(_current.text, _next.text);
      if (!mounted) return;
      showSuccess(context, context.l10n.passwordChanged);
      context.pop();
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final v = Validators(l);
    return Scaffold(
      appBar: AppBar(title: Text(l.passwordTitle)),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(Space.gutter), children: [
          TextFormField(controller: _current, obscureText: true, validator: v.required, decoration: InputDecoration(labelText: l.passwordCurrent)),
          const SizedBox(height: Space.md),
          TextFormField(controller: _next, obscureText: true, validator: v.password, decoration: InputDecoration(labelText: l.passwordNew, helperText: l.authPasswordRules)),
          const SizedBox(height: Space.md),
          TextFormField(controller: _repeat, obscureText: true, validator: (s) => s != _next.text ? l.validationPasswordMismatch : null, decoration: InputDecoration(labelText: l.authPasswordRepeat)),
          const SizedBox(height: Space.xl),
          AppButton(label: l.commonSave, loading: _busy, onPressed: _save),
        ]),
      ),
    );
  }
}

class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});
  @override
  ConsumerState<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final _confirm = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    setState(() => _busy = true);
    try {
      await ref.read(authControllerProvider.notifier).deleteAccount();
      if (mounted) showSuccess(context, context.l10n.deleteDone);
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final ok = _confirm.text.trim().toUpperCase() == l.deleteConfirmWord;
    return Scaffold(
      appBar: AppBar(title: Text(l.deleteTitle)),
      body: ListView(padding: const EdgeInsets.all(Space.gutter), children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(color: c.dangerSoft, borderRadius: BorderRadius.circular(Radii.md)),
          child: Icon(Icons.warning_amber_rounded, color: c.danger, size: 30),
        ),
        const SizedBox(height: Space.lg),
        Text(l.deleteBody, style: context.text.bodyLarge),
        const SizedBox(height: Space.xl),
        TextField(controller: _confirm, onChanged: (_) => setState(() {}), textCapitalization: TextCapitalization.characters, decoration: InputDecoration(labelText: l.deleteConfirmLabel)),
        const SizedBox(height: Space.xl),
        AppButton(label: l.deleteButton, style: AppButtonStyle.danger, loading: _busy, onPressed: ok ? _delete : null),
      ]),
    );
  }
}

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final faqs = [(l.helpQ1, l.helpA1), (l.helpQ2, l.helpA2), (l.helpQ3, l.helpA3), (l.helpQ4, l.helpA4)];
    return Scaffold(
      appBar: AppBar(title: Text(l.helpTitle)),
      body: ListView(padding: const EdgeInsets.all(Space.gutter), children: [
        for (final (q, a) in faqs)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.sm),
            child: Panel(
              padding: EdgeInsets.zero,
              child: Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  title: Text(q, style: context.text.titleSmall),
                  childrenPadding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.md),
                  children: [Text(a, style: context.text.bodyMedium?.copyWith(color: c.textSecondary))],
                ),
              ),
            ),
          ),
        const SizedBox(height: Space.lg),
        Text(l.helpContact, style: context.text.titleSmall),
        const SizedBox(height: Space.xs),
        Text(l.helpContactBody, style: context.text.bodyMedium?.copyWith(color: c.textSecondary)),
      ]),
    );
  }
}

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final config = ref.read(appConfigProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.aboutTitle)),
      body: ListView(padding: const EdgeInsets.all(Space.gutter), children: [
        const Center(child: AppLogo(size: 64)),
        const SizedBox(height: Space.md),
        Center(child: Text(l.appName, style: context.text.headlineSmall)),
        Center(child: Text(l.aboutVersion('1.0.0'), style: context.text.bodySmall?.copyWith(color: c.textTertiary))),
        const SizedBox(height: Space.xl),
        Text(l.aboutBody, style: context.text.bodyLarge),
        const SizedBox(height: Space.lg),
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.aboutProject, style: context.text.titleSmall),
            const Divider(height: Space.lg),
            MetricTile(label: l.aboutTeam, value: 'Furkan Doğan\nSercan Gönlüşen\nCihat Bartık'),
            const Divider(height: Space.lg),
            MetricTile(label: l.aboutAdvisor, value: 'Fuat Candan'),
          ]),
        ),
        if (!config.isProduction) ...[
          const SizedBox(height: Space.md),
          Text(l.aboutDemoNote, style: context.text.bodySmall?.copyWith(color: c.textTertiary)),
        ],
        const SizedBox(height: Space.md),
        AppButton(label: l.aboutLicenses, style: AppButtonStyle.ghost, onPressed: () => showLicensePage(context: context, applicationName: l.appName, applicationVersion: '1.0.0')),
      ]),
    );
  }
}
