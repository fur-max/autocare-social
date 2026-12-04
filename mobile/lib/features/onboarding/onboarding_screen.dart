import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/preferences.dart';
import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/progress_ring.dart';
import '../../core/widgets/surfaces.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _page = PageController();
  int _index = 0;

  Future<void> _finish() async {
    await ref.read(preferencesProvider.notifier).completeOnboarding();
    if (mounted) context.go('/login');
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final pages = [
      (l.onboarding1Title, l.onboarding1Body, const _TimelineArt()),
      (l.onboarding2Title, l.onboarding2Body, const _ReminderArt()),
      (l.onboarding3Title, l.onboarding3Body, const _CommunityArt()),
    ];
    final last = _index == pages.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.gutter, Space.sm, Space.xs, 0),
            child: Row(children: [
              const AppLogo(size: 28),
              const SizedBox(width: Space.sm),
              Text(l.appName, style: context.text.titleMedium),
              const Spacer(),
              AnimatedOpacity(
                opacity: last ? 0 : 1,
                duration: Motion.fast,
                child: TextButton(onPressed: last ? null : _finish, child: Text(l.commonSkip)),
              ),
            ]),
          ),
          Expanded(
            child: PageView.builder(
              controller: _page,
              itemCount: pages.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.gutter),
                child: Column(children: [
                  Expanded(child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: SizedBox(width: 340, child: pages[i].$3)))),
                  Align(alignment: Alignment.centerLeft, child: Text(pages[i].$1, style: context.text.displaySmall)),
                  const SizedBox(height: Space.sm),
                  Align(alignment: Alignment.centerLeft, child: Text(pages[i].$2, style: context.text.bodyLarge?.copyWith(color: c.textSecondary))),
                  const SizedBox(height: Space.xl),
                ]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.gutter, 0, Space.gutter, Space.lg),
            child: Row(children: [
              for (var i = 0; i < pages.length; i++)
                AnimatedContainer(
                  duration: Motion.medium,
                  curve: Motion.emphasized,
                  margin: const EdgeInsets.only(right: 6),
                  width: i == _index ? 26 : 8,
                  height: 8,
                  decoration: BoxDecoration(color: i == _index ? c.brand : c.border, borderRadius: BorderRadius.circular(4)),
                ),
              const Spacer(),
              SizedBox(
                width: 160,
                child: AppButton(
                  label: last ? l.onboardingStart : l.commonContinue,
                  onPressed: last ? _finish : () => _page.nextPage(duration: Motion.slow, curve: Motion.emphasized),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _TimelineArt extends StatelessWidget {
  const _TimelineArt();
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget row(IconData icon, String title, String meta, Color color) => Padding(
          padding: const EdgeInsets.only(bottom: Space.sm),
          child: Panel(
            child: Row(children: [
              Container(width: 40, height: 40, decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(Radii.sm)), child: Icon(icon, color: color, size: 20)),
              const SizedBox(width: Space.sm),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: context.text.titleSmall), Text(meta, style: context.text.bodySmall?.copyWith(color: c.textSecondary))])),
            ]),
          ),
        );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 340),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        CarIllustration(tint: c.brand),
        const SizedBox(height: Space.lg),
        row(Icons.oil_barrel_rounded, '5W-30 · 85.100 km', '12.01 · Servis', c.brand),
        row(Icons.trip_origin_rounded, '225/45 R17 × 4', '08.05 · Lastikçi', c.success),
        row(Icons.verified_rounded, 'TÜVTÜRK', '21.03 · Muayene', c.warning),
      ]),
    );
  }
}

class _ReminderArt extends StatelessWidget {
  const _ReminderArt();
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 340),
      child: Panel(
        padding: const EdgeInsets.all(Space.xl),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ProgressRing(value: 0.85, color: c.warning, size: 150, stroke: 12, child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('1.500', style: context.text.displaySmall),
            Text('km', style: context.text.bodyMedium?.copyWith(color: c.textSecondary)),
          ])),
          const SizedBox(height: Space.xl),
          Row(children: [
            Icon(Icons.speed_rounded, color: c.textSecondary, size: 18),
            const SizedBox(width: Space.xs),
            Expanded(child: Text('20.000 + 10.000 → 30.000 km', style: context.text.bodyMedium)),
          ]),
          const SizedBox(height: Space.xs),
          Row(children: [
            Icon(Icons.event_rounded, color: c.textSecondary, size: 18),
            const SizedBox(width: Space.xs),
            Expanded(child: Text('+12 ay', style: context.text.bodyMedium)),
          ]),
        ]),
      ),
    );
  }
}

class _CommunityArt extends StatelessWidget {
  const _CommunityArt();
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget card(String title, int score, Color color, double indent) => Padding(
          padding: EdgeInsets.only(left: indent, bottom: Space.sm),
          child: Panel(
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: context.text.titleSmall),
                const SizedBox(height: 4),
                Text('Volkswagen Golf · 2017', style: context.text.bodySmall?.copyWith(color: c.textSecondary)),
              ])),
              Pill('%$score', fg: color, bg: color.withValues(alpha: 0.14)),
            ]),
          ),
        );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 340),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        card('Fren yaparken titreşim', 92, c.success, 0),
        card('Frenlemede direksiyon sallanıyor', 81, c.success, Space.lg),
        card('Yüksek hızda titreme', 58, c.warning, Space.xxl),
      ]),
    );
  }
}
