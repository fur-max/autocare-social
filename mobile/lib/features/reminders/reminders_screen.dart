import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/surfaces.dart';
import '../dashboard/data/dashboard_repository.dart';
import '../maintenance/data/maintenance_models.dart';
import '../maintenance/data/maintenance_repository.dart';
import 'reminder_widgets.dart';

/// Maintenance schedule ("bakım takvimi"): every plan grouped by urgency, with the details
/// that explain each status (thresholds, last service, interval, estimates).
class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key, required this.vehicleId});
  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final summary = ref.watch(remindersProvider(vehicleId));
    return Scaffold(
      appBar: AppBar(
        title: Text(l.remindersTitle),
        actions: [IconAction(icon: Icons.add_rounded, tooltip: l.remindersAddPlan, onPressed: () => showPlanEditor(context, ref, vehicleId: vehicleId)), const SizedBox(width: Space.xs)],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(remindersProvider(vehicleId).future),
        child: AsyncBody<ReminderSummary?>(
          value: summary,
          onRetry: () => ref.invalidate(remindersProvider(vehicleId)),
          data: (s) {
            if (s == null || s.reminders.isEmpty) {
              return ListView(children: [
                EmptyState(icon: Icons.event_note_rounded, title: l.remindersEmpty, body: l.remindersEmptyBody, action: l.remindersAddPlan, onAction: () => showPlanEditor(context, ref, vehicleId: vehicleId)),
              ]);
            }
            final groups = <(String, List<Reminder>)>[
              (l.remindersSectionAttention, s.reminders.where((r) => r.result.status == ReminderStatus.overdue || r.result.status == ReminderStatus.due).toList()),
              (l.remindersSectionUpcoming, s.reminders.where((r) => r.result.status == ReminderStatus.upcoming).toList()),
              (l.remindersSectionOk, s.reminders.where((r) => r.result.status == ReminderStatus.ok).toList()),
              (l.remindersSectionUnknown, s.reminders.where((r) => r.result.status == ReminderStatus.insufficientData).toList()),
            ];
            var i = 0;
            return ListView(padding: const EdgeInsets.only(bottom: Space.xxxl), children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.gutter, Space.xs, Space.gutter, 0),
                child: Panel(
                  onTap: () => showScoreExplanation(context, s.score),
                  child: Row(children: [
                    Text(s.score.score == null ? '—' : '${s.score.score}', style: context.text.displaySmall),
                    const SizedBox(width: Space.md),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(l.homeTrackingScore, style: context.text.titleSmall),
                        Text(l.homeTrackingScoreHint, style: context.text.bodySmall?.copyWith(color: context.colors.textSecondary)),
                      ]),
                    ),
                    Icon(Icons.info_outline_rounded, color: context.colors.textTertiary),
                  ]),
                ),
              ),
              for (final (title, items) in groups)
                if (items.isNotEmpty) ...[
                  SectionHeader('$title · ${items.length}'),
                  for (final r in items)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(Space.gutter, 0, Space.gutter, Space.sm),
                      child: EntranceFade(index: i++, child: ReminderTile(reminder: r, onTap: () => _showDetail(context, ref, r))),
                    ),
                ],
            ]);
          },
        ),
      ),
    );
  }

  void _showDetail(BuildContext context, WidgetRef ref, Reminder r) {
    final l = context.l10n;
    final lang = context.lang;
    showAppSheet<void>(context, builder: (ctx) {
      final c = ctx.colors;
      final res = r.result;
      final interval = [
        if (r.intervalKm != null) l.reminderEveryKm(formatKm(r.intervalKm!, lang)),
        if (r.intervalMonths != null) l.reminderEveryMonths(r.intervalMonths!),
      ].join(' / ');
      return Padding(
        padding: const EdgeInsets.fromLTRB(0, 0, 0, Space.lg),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SheetHeader(title: r.label.of(lang)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.gutter),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                StatusPill(res.status),
                const SizedBox(width: Space.sm),
                if (res.triggeredBy.isNotEmpty) Text(triggerText(l, res), style: ctx.text.bodySmall?.copyWith(color: c.textSecondary)),
              ]),
              const SizedBox(height: Space.lg),
              Panel(
                color: c.surfaceRaised,
                child: Column(children: [
                  if (res.nextDueMileage != null) MetricTile(icon: Icons.speed_rounded, label: l.maintenanceNextMileage, value: l.commonKm(formatKm(res.nextDueMileage!, lang))),
                  if (res.remainingKm != null) ...[const Divider(height: Space.lg), MetricTile(icon: Icons.route_rounded, label: l.vehicleMileage, value: res.remainingKm! >= 0 ? l.reminderKmLeft(formatKm(res.remainingKm!, lang)) : l.reminderKmOver(formatKm(-res.remainingKm!, lang)))],
                  if (res.nextDueDate != null) ...[const Divider(height: Space.lg), MetricTile(icon: Icons.event_rounded, label: l.maintenanceNextDate, value: formatDate(res.nextDueDate!, lang))],
                  if (res.remainingDays != null) ...[const Divider(height: Space.lg), MetricTile(icon: Icons.hourglass_bottom_rounded, label: l.maintenanceDate, value: res.remainingDays! >= 0 ? l.reminderDaysLeft(res.remainingDays!) : l.reminderDaysOver(-res.remainingDays!))],
                  if (interval.isNotEmpty) ...[const Divider(height: Space.lg), MetricTile(icon: Icons.repeat_rounded, label: l.planTitle, value: interval)],
                ]),
              ),
              const SizedBox(height: Space.md),
              Text(
                r.lastServiceDate != null ? l.reminderLastService(formatDate(r.lastServiceDate!, lang), l.commonKm(formatKm(r.lastServiceMileage ?? 0, lang))) : l.reminderNoLastService,
                style: ctx.text.bodyMedium,
              ),
              if (r.estimatedMileageDueDate != null) ...[
                const SizedBox(height: Space.xs),
                Text(l.reminderEstimated(formatDate(r.estimatedMileageDueDate!, lang)), style: ctx.text.bodyMedium?.copyWith(color: c.textSecondary)),
                Text(l.reminderEstimatedHint, style: ctx.text.bodySmall?.copyWith(color: c.textTertiary)),
              ],
              if (res.mileageStale) ...[
                const SizedBox(height: Space.xs),
                Text(l.reminderWarnStale, style: ctx.text.bodySmall?.copyWith(color: c.warning)),
              ],
              const SizedBox(height: Space.xl),
              AppButton(label: l.maintenanceAdd, icon: Icons.add_task_rounded, onPressed: () {
                Navigator.pop(ctx);
                context.push('/maintenance/new?vehicleId=$vehicleId&categoryId=${r.categoryId}');
              }),
              const SizedBox(height: Space.sm),
              AppButton(label: l.planTitle, style: AppButtonStyle.secondary, icon: Icons.tune_rounded, onPressed: () {
                Navigator.pop(ctx);
                showPlanEditor(context, ref, vehicleId: vehicleId, categoryId: r.categoryId, intervalKm: r.intervalKm, intervalMonths: r.intervalMonths, hasPlan: r.planId != null);
              }),
            ]),
          ),
        ]),
      );
    });
  }
}

/// Create or edit a plan. Suggested values are labelled as general guidance.
Future<void> showPlanEditor(BuildContext context, WidgetRef ref, {required String vehicleId, String? categoryId, int? intervalKm, int? intervalMonths, bool hasPlan = false}) {
  return showAppSheet<void>(context, builder: (_) => _PlanEditor(vehicleId: vehicleId, categoryId: categoryId, intervalKm: intervalKm, intervalMonths: intervalMonths, hasPlan: hasPlan));
}

class _PlanEditor extends ConsumerStatefulWidget {
  const _PlanEditor({required this.vehicleId, this.categoryId, this.intervalKm, this.intervalMonths, required this.hasPlan});
  final String vehicleId;
  final String? categoryId;
  final int? intervalKm;
  final int? intervalMonths;
  final bool hasPlan;
  @override
  ConsumerState<_PlanEditor> createState() => _PlanEditorState();
}

class _PlanEditorState extends ConsumerState<_PlanEditor> {
  late String? _cat = widget.categoryId;
  late final _km = TextEditingController(text: widget.intervalKm?.toString() ?? '');
  late final _months = TextEditingController(text: widget.intervalMonths?.toString() ?? '');
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _km.dispose();
    _months.dispose();
    super.dispose();
  }

  void _invalidate() {
    ref
      ..invalidate(remindersProvider(widget.vehicleId))
      ..invalidate(plansProvider(widget.vehicleId))
      ..invalidate(dashboardProvider);
  }

  Future<void> _save() async {
    final l = context.l10n;
    final km = parseIntLoose(_km.text);
    final months = parseIntLoose(_months.text);
    if (_cat == null) return setState(() => _error = l.validationRequired);
    if (km == null && months == null) return setState(() => _error = l.planNeedOne);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(maintenanceRepositoryProvider).savePlan(widget.vehicleId, _cat!, km: km, months: months);
      _invalidate();
      if (!mounted) return;
      showSuccess(context, l.planSaved);
      Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => _error = describeError(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove() async {
    setState(() => _busy = true);
    try {
      await ref.read(maintenanceRepositoryProvider).deletePlan(widget.vehicleId, _cat!);
      _invalidate();
      if (mounted) Navigator.pop(context);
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
    final lang = context.lang;
    final cats = ref.watch(categoriesProvider).valueOrNull ?? const <MaintenanceCategory>[];
    final selected = cats.where((x) => x.id == _cat).firstOrNull;
    final suggestion = selected == null
        ? null
        : [
            if (selected.suggestedIntervalKm != null) l.reminderEveryKm(formatKm(selected.suggestedIntervalKm!, lang)),
            if (selected.suggestedIntervalMonths != null) l.reminderEveryMonths(selected.suggestedIntervalMonths!),
          ].join(' / ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, Space.lg),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SheetHeader(title: l.planTitle, subtitle: l.planSubtitle),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.gutter),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (widget.categoryId == null) ...[
              Text(l.planCategory, style: context.text.labelLarge),
              const SizedBox(height: Space.xs),
              Wrap(spacing: Space.xs, runSpacing: Space.xs, children: [
                for (final x in cats)
                  ChoiceChip(
                    avatar: Icon(categoryIcon(x.key), size: 16),
                    label: Text(x.label.of(lang)),
                    selected: _cat == x.id,
                    onSelected: (_) => setState(() => _cat = x.id),
                  ),
              ]),
              const SizedBox(height: Space.lg),
            ] else if (selected != null) ...[
              Row(children: [Icon(categoryIcon(selected.key), color: c.brand), const SizedBox(width: Space.sm), Text(selected.label.of(lang), style: context.text.titleMedium)]),
              const SizedBox(height: Space.lg),
            ],
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _km,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                  decoration: InputDecoration(labelText: l.planIntervalKm, suffixText: 'km'),
                ),
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: TextField(
                  controller: _months,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
                  decoration: InputDecoration(labelText: l.planIntervalMonths),
                ),
              ),
            ]),
            if (suggestion != null && suggestion.isNotEmpty) ...[
              const SizedBox(height: Space.sm),
              Row(children: [
                Expanded(child: Text(l.planSuggested(suggestion), style: context.text.bodySmall?.copyWith(color: c.textSecondary))),
                TextButton(
                  onPressed: () => setState(() {
                    _km.text = selected!.suggestedIntervalKm?.toString() ?? '';
                    _months.text = selected.suggestedIntervalMonths?.toString() ?? '';
                  }),
                  child: Text(l.planUseSuggested),
                ),
              ]),
            ],
            if (_error != null) Padding(padding: const EdgeInsets.only(top: Space.xs), child: Text(_error!, style: context.text.bodySmall?.copyWith(color: c.danger))),
            const SizedBox(height: Space.lg),
            AppButton(label: l.commonSave, loading: _busy, onPressed: _save),
            if (widget.hasPlan) AppButton(label: l.planRemove, style: AppButtonStyle.ghost, onPressed: _busy ? null : _remove),
          ]),
        ),
      ]),
    );
  }
}
