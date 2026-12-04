import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/progress_ring.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/surfaces.dart';
import '../authentication/auth_controller.dart';
import '../community/post_card.dart';
import '../garage/mileage_sheet.dart';
import '../maintenance/data/maintenance_models.dart';
import '../maintenance/data/maintenance_repository.dart';
import '../notifications/data/notifications_repository.dart';
import '../reminders/reminder_widgets.dart';
import 'data/dashboard.dart';
import 'data/dashboard_repository.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dash = ref.watch(dashboardProvider);
    Future<void> refresh() async {
      ref.invalidate(unreadCountProvider);
      final _ = await ref.refresh(dashboardProvider.future);
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: refresh,
          child: AsyncBody<Dashboard>(
            value: dash,
            onRetry: () => ref.invalidate(dashboardProvider),
            loading: const _HomeSkeleton(),
            data: (d) => d.activeVehicle == null ? _EmptyGarage(d: d) : _HomeContent(d: d),
          ),
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.firstName, required this.unread});
  final String firstName;
  final int unread;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? l.homeGreetingMorning(firstName) : (hour < 18 ? l.homeGreetingAfternoon(firstName) : l.homeGreetingEvening(firstName));
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.gutter, Space.md, Space.sm, Space.xs),
      child: Row(children: [
        Expanded(child: Text(greeting, style: context.text.headlineSmall, maxLines: 1, overflow: TextOverflow.ellipsis)),
        IconAction(icon: Icons.notifications_none_rounded, tooltip: l.navNotifications, badge: unread, onPressed: () => context.go('/notifications')),
      ]),
    );
  }
}

class _EmptyGarage extends StatelessWidget {
  const _EmptyGarage({required this.d});
  final Dashboard d;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ListView(children: [
      _Header(firstName: d.firstName, unread: d.unreadNotifications),
      const SizedBox(height: Space.xxl),
      EmptyState(icon: Icons.garage_rounded, title: l.homeEmptyGarageTitle, body: l.homeEmptyGarageBody, action: l.homeAddFirstVehicle, onAction: () => context.push('/vehicles/new')),
    ]);
  }
}

class _HomeContent extends ConsumerWidget {
  const _HomeContent({required this.d});
  final Dashboard d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final v = d.activeVehicle!;
    final reminders = d.reminders;
    final auth = ref.watch(authControllerProvider);
    final cats = {for (final cat in ref.watch(categoriesProvider).valueOrNull ?? const <MaintenanceCategory>[]) cat.id: cat};
    final lang = context.lang;
    var i = 0;

    return ListView(
      padding: const EdgeInsets.only(bottom: Space.xxxl),
      children: [
        if (d.fromCache) const OfflineBanner(),
        _Header(firstName: d.firstName, unread: d.unreadNotifications),
        if (!auth.emailVerified && auth.profile != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.gutter, Space.xs, Space.gutter, 0),
            child: Panel(
              color: c.brandSoft,
              onTap: () => context.push('/verify-email'),
              padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
              child: Row(children: [
                Icon(Icons.mark_email_unread_outlined, color: c.brand, size: 20),
                const SizedBox(width: Space.sm),
                Expanded(child: Text(l.homeVerifyBanner, style: context.text.bodySmall)),
                Icon(Icons.chevron_right_rounded, color: c.brand),
              ]),
            ),
          ),

        // ---------------- hero vehicle
        EntranceFade(
          index: i++,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Space.gutter, Space.md, Space.gutter, 0),
            child: Panel(
              padding: EdgeInsets.zero,
              onTap: () => context.go('/garage/${v.id}'),
              child: Column(children: [
                VehicleVisual(vehicleId: v.id, photoUrl: v.photoUrl, color: v.color, height: 190, radius: Radii.md),
                Padding(
                  padding: const EdgeInsets.fromLTRB(Space.md, Space.md, Space.sm, Space.md),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${v.make} · ${v.year}'.toUpperCase(), style: context.text.labelSmall?.copyWith(color: c.textTertiary)),
                        const SizedBox(height: 2),
                        Text(v.model, style: context.text.headlineMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: Space.sm),
                        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                          AnimatedNumber(value: v.mileage, format: (n) => formatKm(n, lang), style: context.text.displaySmall),
                          const SizedBox(width: 6),
                          Text('km', style: context.text.titleMedium?.copyWith(color: c.textSecondary)),
                        ]),
                        Text(l.homeMileageUpdated(relativeTime(l, v.mileageUpdatedAt, lang)), style: context.text.bodySmall?.copyWith(color: c.textTertiary)),
                      ]),
                    ),
                    IconAction(icon: Icons.edit_road_rounded, tooltip: l.mileageSheetTitle, filled: true, onPressed: () => showMileageSheet(context, v)),
                  ]),
                ),
              ]),
            ),
          ),
        ),

        if (reminders?.mileageStale == true)
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.gutter, Space.sm, Space.gutter, 0),
            child: Panel(
              color: c.warningSoft,
              padding: const EdgeInsets.fromLTRB(Space.md, Space.sm, Space.xs, Space.sm),
              child: Row(children: [
                Icon(Icons.schedule_rounded, color: c.warning, size: 20),
                const SizedBox(width: Space.sm),
                Expanded(child: Text(l.homeStaleMileage(v.daysSinceMileageUpdate), style: context.text.bodySmall)),
                TextButton(onPressed: () => showMileageSheet(context, v), child: Text(l.homeUpdate)),
              ]),
            ),
          ),

        // ---------------- maintenance status
        EntranceFade(index: i++, child: _StatusBlock(vehicleId: v.id, summary: reminders)),

        // ---------------- quick actions
        EntranceFade(
          index: i++,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Space.gutter, Space.md, Space.gutter, 0),
            child: Row(children: [
              _QuickAction(icon: Icons.speed_rounded, label: l.homeQuickMileage, onTap: () => showMileageSheet(context, v)),
              _QuickAction(icon: Icons.add_task_rounded, label: l.homeQuickMaintenance, onTap: () => context.push('/maintenance/new?vehicleId=${v.id}')),
              _QuickAction(icon: Icons.campaign_outlined, label: l.homeQuickIssue, onTap: () => context.push('/compose?vehicleId=${v.id}')),
              _QuickAction(icon: Icons.event_note_rounded, label: l.homeQuickReminders, onTap: () => context.go('/garage/${v.id}/reminders')),
            ]),
          ),
        ),

        // ---------------- recent activity
        SectionHeader(l.homeRecentActivity, action: d.recentRecords.isEmpty ? null : l.commonSeeAll, onAction: () => context.go('/garage/${v.id}/maintenance')),
        if (d.recentRecords.isEmpty)
          Padding(padding: const EdgeInsets.symmetric(horizontal: Space.gutter), child: Text(l.homeNoActivity, style: context.text.bodyMedium?.copyWith(color: c.textSecondary)))
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.gutter),
            child: Panel(
              padding: const EdgeInsets.symmetric(vertical: Space.xs),
              child: Column(children: [
                for (final (idx, r) in d.recentRecords.indexed) ...[
                  if (idx > 0) Divider(indent: 64, color: c.border),
                  ListTile(
                    onTap: () => context.push('/maintenance/${r.id}'),
                    leading: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(color: c.brandSoft, borderRadius: BorderRadius.circular(Radii.sm)),
                      child: Icon(categoryIcon(cats[r.categoryId]?.key ?? 'custom'), color: c.brand, size: 20),
                    ),
                    title: Text(cats[r.categoryId]?.label.of(lang) ?? '—'),
                    subtitle: Text('${formatDate(r.date, lang)} · ${l.commonKm(formatKm(r.mileage, lang))}'),
                    trailing: r.cost == null ? null : Text(formatMoney(r.cost!, lang, currency: r.currency), style: context.text.titleSmall),
                  ),
                ],
              ]),
            ),
          ),

        // ---------------- community
        SectionHeader(l.homeCommunityForYou(v.model), action: l.commonSeeAll, onAction: () => context.go('/community')),
        if (d.relevantPosts.isEmpty)
          Padding(padding: const EdgeInsets.symmetric(horizontal: Space.gutter), child: Text(l.homeNoCommunity, style: context.text.bodyMedium?.copyWith(color: c.textSecondary)))
        else
          SizedBox(
            height: 196,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: Space.gutter),
              itemCount: d.relevantPosts.length,
              separatorBuilder: (_, __) => const SizedBox(width: Space.sm),
              itemBuilder: (_, idx) => SizedBox(
                width: MediaQuery.sizeOf(context).width * 0.78,
                child: PostCard(post: d.relevantPosts[idx], compact: true, onTap: () => context.go('/community/posts/${d.relevantPosts[idx].id}')),
              ),
            ),
          ),
      ],
    );
  }
}

class _StatusBlock extends StatelessWidget {
  const _StatusBlock({required this.vehicleId, required this.summary});
  final String vehicleId;
  final ReminderSummary? summary;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final lang = context.lang;
    final s = summary;
    final next = s?.next;
    final score = s?.score.score;
    final scoreColor = score == null ? c.textTertiary : (score >= 80 ? c.success : (score >= 50 ? c.warning : c.danger));
    final overdue = s?.overdue.length ?? 0;

    if (s == null || s.reminders.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(Space.gutter, Space.md, Space.gutter, 0),
        child: Panel(
          onTap: () => context.go('/garage/$vehicleId/reminders'),
          child: Row(children: [
            Icon(Icons.event_available_rounded, color: c.brand),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.homeNoPlans, style: context.text.titleSmall),
                const SizedBox(height: 2),
                Text(l.homeNoPlansBody, style: context.text.bodySmall?.copyWith(color: c.textSecondary)),
              ]),
            ),
            Icon(Icons.chevron_right_rounded, color: c.textTertiary),
          ]),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.gutter, Space.md, Space.gutter, 0),
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(
            width: 128,
            child: Panel(
              onTap: () => showScoreExplanation(context, s.score),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                ProgressRing(
                  value: score == null ? null : score / 100,
                  color: scoreColor,
                  size: 78,
                  child: Text(score == null ? '—' : '$score', style: context.text.headlineSmall?.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
                ),
                const SizedBox(height: Space.sm),
                Text(l.homeTrackingScore, textAlign: TextAlign.center, style: context.text.labelMedium),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.info_outline_rounded, size: 12, color: c.textTertiary),
                  const SizedBox(width: 3),
                  Flexible(child: Text(l.homeTrackingScoreHint, textAlign: TextAlign.center, maxLines: 2, style: context.text.labelSmall?.copyWith(color: c.textTertiary, fontWeight: FontWeight.w500))),
                ]),
              ]),
            ),
          ),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Panel(
              onTap: () => context.go('/garage/$vehicleId/reminders'),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.homeNextService.toUpperCase(), style: context.text.labelSmall?.copyWith(color: c.textTertiary)),
                const SizedBox(height: Space.xs),
                if (next != null) ...[
                  Row(children: [
                    Icon(categoryIcon(next.categoryKey), size: 20, color: statusColors(c, next.result.status).$1),
                    const SizedBox(width: Space.xs),
                    Expanded(child: Text(next.label.of(lang), style: context.text.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ]),
                  const SizedBox(height: Space.xxs),
                  Text(remainingText(l, next.result, lang), style: context.text.bodySmall?.copyWith(color: c.textSecondary)),
                  const SizedBox(height: Space.sm),
                  IntervalBar(progress: next.result.progress, color: statusColors(c, next.result.status).$1),
                  const SizedBox(height: Space.sm),
                  StatusPill(next.result.status, dense: true),
                ] else
                  Text(l.statusInsufficient, style: context.text.bodyMedium),
                const Spacer(),
                const SizedBox(height: Space.sm),
                Row(children: [
                  Icon(overdue > 0 ? Icons.warning_amber_rounded : Icons.check_circle_outline_rounded, size: 16, color: overdue > 0 ? c.danger : c.success),
                  const SizedBox(width: 4),
                  Expanded(child: Text(overdue > 0 ? l.homeOverdueCount(overdue) : l.homeAllGood, style: context.text.labelMedium?.copyWith(color: overdue > 0 ? c.danger : c.success))),
                ]),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Expanded(
      child: Pressable(
        onTap: onTap,
        semanticLabel: label,
        child: Column(children: [
          Container(
            height: 56,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(Radii.md)),
            child: Center(child: Icon(icon, color: c.textPrimary)),
          ),
          const SizedBox(height: 6),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.labelMedium?.copyWith(color: c.textSecondary)),
        ]),
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();
  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(Space.gutter),
        physics: const NeverScrollableScrollPhysics(),
        children: const [
          Skeleton(height: 28, width: 220),
          SizedBox(height: Space.lg),
          Skeleton(height: 300, radius: Radii.md),
          SizedBox(height: Space.md),
          Row(children: [Expanded(child: Skeleton(height: 150, radius: Radii.md)), SizedBox(width: Space.sm), Expanded(flex: 2, child: Skeleton(height: 150, radius: Radii.md))]),
          SizedBox(height: Space.md),
          Skeleton(height: 72, radius: Radii.md),
        ],
      );
}
