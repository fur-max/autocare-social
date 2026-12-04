import 'package:material_ui/material_ui.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/utils/labels.dart';
import 'data/maintenance_models.dart';

/// Timeline row: date rail + category, workshop, mileage and cost.
class RecordTimelineTile extends StatelessWidget {
  const RecordTimelineTile({super.key, required this.record, required this.category, required this.isFirst, required this.isLast, this.onTap});
  final MaintenanceRecord record;
  final MaintenanceCategory? category;
  final bool isFirst;
  final bool isLast;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final lang = context.lang;
    final l = context.l10n;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.gutter),
        child: IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
              width: 52,
              child: Padding(
                padding: const EdgeInsets.only(top: Space.md),
                child: Column(children: [
                  Text('${record.date.day}', style: context.text.titleLarge?.copyWith(height: 1)),
                  Text(formatMonth(record.date, lang).toUpperCase(), style: context.text.labelSmall?.copyWith(color: c.textTertiary)),
                  Text('${record.date.year}', style: context.text.labelSmall?.copyWith(color: c.textTertiary, fontWeight: FontWeight.w500)),
                ]),
              ),
            ),
            SizedBox(
              width: 22,
              child: Column(children: [
                Expanded(child: Container(width: 2, color: isFirst ? Colors.transparent : c.border)),
                Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle, color: c.brand, border: Border.all(color: c.background, width: 2))),
                Expanded(flex: 4, child: Container(width: 2, color: isLast ? Colors.transparent : c.border)),
              ]),
            ),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: Space.sm),
                child: Container(
                  padding: const EdgeInsets.all(Space.md),
                  decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(Radii.md)),
                  child: Row(children: [
                    Icon(categoryIcon(category?.key ?? 'custom'), color: c.brand, size: 22),
                    const SizedBox(width: Space.sm),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(category?.label.of(lang) ?? '—', style: context.text.titleSmall),
                        const SizedBox(height: 2),
                        Text(
                          [l.commonKm(formatKm(record.mileage, lang)), if (record.serviceName != null) record.serviceName!].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall?.copyWith(color: c.textSecondary),
                        ),
                      ]),
                    ),
                    if (record.cost != null) Text(formatMoney(record.cost!, lang, currency: record.currency), style: context.text.titleSmall),
                    if (record.documentUrl != null) Padding(padding: const EdgeInsets.only(left: Space.xs), child: Icon(Icons.attach_file_rounded, size: 16, color: c.textTertiary)),
                  ]),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
