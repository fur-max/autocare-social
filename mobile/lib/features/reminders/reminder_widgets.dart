import 'package:material_ui/material_ui.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/progress_ring.dart';
import '../../core/widgets/surfaces.dart';
import '../maintenance/data/maintenance_models.dart';

/// "1.500 km left · 47 days left" — the most relevant remaining values.
String remainingText(AppLocalizations l, ReminderResult r, String lang) {
  final parts = <String>[];
  final km = r.remainingKm;
  final d = r.remainingDays;
  if (km != null) parts.add(km >= 0 ? l.reminderKmLeft(formatKm(km, lang)) : l.reminderKmOver(formatKm(-km, lang)));
  if (d != null) parts.add(d >= 0 ? l.reminderDaysLeft(d) : l.reminderDaysOver(-d));
  return parts.join(' · ');
}

String triggerText(AppLocalizations l, ReminderResult r) {
  if (r.triggeredBy.length == 2) return l.reminderTriggeredBoth;
  if (r.triggeredBy.contains('mileage')) return l.reminderTriggeredMileage;
  if (r.triggeredBy.contains('date')) return l.reminderTriggeredDate;
  return '';
}

class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key, this.dense = false});
  final ReminderStatus status;
  final bool dense;
  @override
  Widget build(BuildContext context) {
    final (fg, bg) = statusColors(context.colors, status);
    return Pill(statusLabel(context.l10n, status), fg: fg, bg: bg, dense: dense);
  }
}

class ReminderTile extends StatelessWidget {
  const ReminderTile({super.key, required this.reminder, this.onTap});
  final Reminder reminder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final r = reminder.result;
    final (fg, bg) = statusColors(c, r.status);
    final lang = context.lang;
    final sub = r.status == ReminderStatus.insufficientData
        ? (r.warnings.contains('NO_LAST_SERVICE') ? l.reminderWarnNoLast : r.warnings.contains('MILEAGE_MISSING') ? l.reminderWarnMissingMileage : l.statusInsufficient)
        : remainingText(l, r, lang);
    return Panel(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(Radii.sm)),
            child: Icon(categoryIcon(reminder.categoryKey), color: fg, size: 22),
          ),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(reminder.label.of(lang), style: context.text.titleSmall),
              const SizedBox(height: 2),
              Text(sub, style: context.text.bodySmall?.copyWith(color: c.textSecondary)),
            ]),
          ),
          StatusPill(r.status, dense: true),
        ]),
        if (r.progress != null) ...[
          const SizedBox(height: Space.sm),
          IntervalBar(progress: r.progress, color: fg),
        ],
        if (r.mileageStale && r.status != ReminderStatus.insufficientData) ...[
          const SizedBox(height: Space.xs),
          Row(children: [
            Icon(Icons.info_outline_rounded, size: 14, color: c.warning),
            const SizedBox(width: 4),
            Text(l.reminderWarnStale, style: context.text.bodySmall?.copyWith(color: c.warning)),
          ]),
        ],
      ]),
    );
  }
}

/// Explains exactly how the tracking score is computed (and what it is not).
Future<void> showScoreExplanation(BuildContext context, TrackingScore score) {
  final l = context.l10n;
  return showAppSheet<void>(context, builder: (ctx) {
    final c = ctx.colors;
    final rows = [
      (ReminderStatus.ok, score.weights['ok'] ?? 1),
      (ReminderStatus.upcoming, score.weights['upcoming'] ?? 0.8),
      (ReminderStatus.due, score.weights['due'] ?? 0.4),
      (ReminderStatus.overdue, score.weights['overdue'] ?? 0),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, Space.xl),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SheetHeader(title: l.scoreExplainTitle, subtitle: l.scoreExplainBody),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.gutter),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.scoreExplainFormula, style: ctx.text.titleSmall),
            const SizedBox(height: Space.sm),
            for (final (s, w) in rows)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.xs),
                child: Row(children: [
                  Expanded(child: Align(alignment: Alignment.centerLeft, child: StatusPill(s, dense: true))),
                  SizedBox(width: 56, child: Text('× ${(w * 100).round()}', style: ctx.text.bodyMedium)),
                  Text('${score.counts[s] ?? 0}', style: ctx.text.titleSmall),
                ]),
              ),
            const SizedBox(height: Space.sm),
            Text(
              score.score == null ? l.scoreExplainNone : '= ${score.score} / 100',
              style: ctx.text.titleMedium?.copyWith(color: c.brand),
            ),
            if ((score.counts[ReminderStatus.insufficientData] ?? 0) > 0) ...[
              const SizedBox(height: Space.xs),
              Text(l.scoreExplainExcluded(score.counts[ReminderStatus.insufficientData]!), style: ctx.text.bodySmall?.copyWith(color: c.textSecondary)),
            ],
          ]),
        ),
      ]),
    );
  });
}
