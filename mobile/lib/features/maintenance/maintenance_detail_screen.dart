import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/surfaces.dart';
import '../dashboard/data/dashboard_repository.dart';
import 'data/maintenance_models.dart';
import 'data/maintenance_repository.dart';

class MaintenanceDetailScreen extends ConsumerWidget {
  const MaintenanceDetailScreen({super.key, required this.recordId});
  final String recordId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final rec = ref.watch(recordProvider(recordId));
    return Scaffold(
      appBar: AppBar(title: Text(l.maintenanceDetail)),
      body: AsyncBody<MaintenanceRecord>(value: rec, onRetry: () => ref.invalidate(recordProvider(recordId)), data: (r) => _Body(r: r)),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.r});
  final MaintenanceRecord r;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final ok = await confirmDialog(context, title: l.maintenanceDeleteTitle, body: l.maintenanceDeleteBody, confirm: l.commonDelete, destructive: true);
    if (!ok || !context.mounted) return;
    try {
      await ref.read(maintenanceRepositoryProvider).delete(r.id);
      ref
        ..invalidate(remindersProvider(r.vehicleId))
        ..invalidate(dashboardProvider)
        ..invalidate(costStatsProvider(r.vehicleId));
      if (!context.mounted) return;
      showSuccess(context, l.commonDeleted);
      context.pop();
    } catch (e) {
      if (context.mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final lang = context.lang;
    final cat = (ref.watch(categoriesProvider).valueOrNull ?? const <MaintenanceCategory>[]).where((x) => x.id == r.categoryId).firstOrNull;
    final source = switch (r.source) { 'demo' => l.maintenanceSourceDemo, 'import' => l.maintenanceSourceImport, _ => l.maintenanceSourceManual };
    return ListView(padding: const EdgeInsets.fromLTRB(Space.gutter, Space.xs, Space.gutter, Space.xxxl), children: [
      Row(children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(color: c.brandSoft, borderRadius: BorderRadius.circular(Radii.md)),
          child: Icon(categoryIcon(cat?.key ?? 'custom'), color: c.brand, size: 28),
        ),
        const SizedBox(width: Space.md),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(cat?.label.of(lang) ?? '—', style: context.text.headlineSmall),
            Text(formatDate(r.date, lang), style: context.text.bodyMedium?.copyWith(color: c.textSecondary)),
          ]),
        ),
      ]),
      const SizedBox(height: Space.xl),
      Panel(
        child: Column(children: [
          MetricTile(icon: Icons.speed_rounded, label: l.maintenanceMileage, value: l.commonKm(formatKm(r.mileage, lang))),
          if (r.serviceName != null) ...[const Divider(height: Space.lg), MetricTile(icon: Icons.storefront_outlined, label: l.maintenanceService, value: r.serviceName!)],
          if (r.cost != null) ...[const Divider(height: Space.lg), MetricTile(icon: Icons.payments_outlined, label: l.maintenanceCost, value: formatMoney(r.cost!, lang, currency: r.currency))],
          if (r.nextDueDate != null) ...[const Divider(height: Space.lg), MetricTile(icon: Icons.event_rounded, label: l.maintenanceNextDate, value: formatDate(r.nextDueDate!, lang))],
          if (r.nextDueMileage != null) ...[const Divider(height: Space.lg), MetricTile(icon: Icons.flag_outlined, label: l.maintenanceNextMileage, value: l.commonKm(formatKm(r.nextDueMileage!, lang)))],
          const Divider(height: Space.lg),
          MetricTile(icon: Icons.source_outlined, label: l.maintenanceSource, value: source),
        ]),
      ),
      if (r.notes != null) ...[
        SectionHeader(l.maintenanceNotes, padding: const EdgeInsets.fromLTRB(0, Space.lg, 0, Space.xs)),
        Panel(child: Text(r.notes!, style: context.text.bodyMedium)),
      ],
      if (r.documentUrl != null) ...[
        SectionHeader(l.maintenanceDocument, padding: const EdgeInsets.fromLTRB(0, Space.lg, 0, Space.xs)),
        Panel(
          onTap: () => showDialog<void>(context: context, builder: (_) => Dialog(child: InteractiveViewer(child: Image.network(r.documentUrl!, errorBuilder: (_, __, ___) => Padding(padding: const EdgeInsets.all(Space.xl), child: Text(l.errorNotFound)))))),
          child: Row(children: [
            Icon(Icons.description_outlined, color: c.brand),
            const SizedBox(width: Space.sm),
            Expanded(child: Text(l.maintenanceDocumentOpen, style: context.text.titleSmall)),
            Icon(Icons.open_in_full_rounded, size: 18, color: c.textTertiary),
          ]),
        ),
      ],
      const SizedBox(height: Space.lg),
      if (r.createdAt != null) Text(l.maintenanceCreated(formatDate(r.createdAt!, lang)), style: context.text.bodySmall?.copyWith(color: c.textTertiary)),
      if (r.updatedAt != null) Text(l.maintenanceUpdatedAt(formatDate(r.updatedAt!, lang)), style: context.text.bodySmall?.copyWith(color: c.textTertiary)),
      const SizedBox(height: Space.xl),
      AppButton(label: l.commonEdit, icon: Icons.edit_outlined, style: AppButtonStyle.secondary, onPressed: () => context.push('/maintenance/${r.id}/edit')),
      const SizedBox(height: Space.sm),
      AppButton(label: l.commonDelete, icon: Icons.delete_outline_rounded, style: AppButtonStyle.ghost, onPressed: () => _delete(context, ref)),
    ]);
  }
}
