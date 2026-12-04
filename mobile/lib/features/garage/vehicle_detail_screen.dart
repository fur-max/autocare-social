import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/surfaces.dart';
import '../authentication/auth_controller.dart';
import '../dashboard/data/dashboard_repository.dart';
import '../maintenance/data/maintenance_models.dart';
import '../maintenance/data/maintenance_repository.dart';
import '../reminders/reminder_widgets.dart';
import 'data/garage_repository.dart';
import 'data/vehicle.dart';
import 'mileage_sheet.dart';

class VehicleDetailScreen extends ConsumerWidget {
  const VehicleDetailScreen({super.key, required this.vehicleId});
  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicle = ref.watch(vehicleProvider(vehicleId));
    return Scaffold(
      body: AsyncBody<Vehicle>(
        value: vehicle,
        onRetry: () => ref.invalidate(vehicleProvider(vehicleId)),
        data: (v) => _Detail(v: v),
      ),
    );
  }
}

class _Detail extends ConsumerStatefulWidget {
  const _Detail({required this.v});
  final Vehicle v;
  @override
  ConsumerState<_Detail> createState() => _DetailState();
}

class _DetailState extends ConsumerState<_Detail> {
  bool _uploading = false;

  Future<void> _pickPhoto() async {
    final l = context.l10n;
    final source = await showAppSheet<ImageSource>(context, builder: (ctx) => Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(leading: const Icon(Icons.photo_camera_outlined), title: Text(l.pickPhotoCamera), onTap: () => Navigator.pop(ctx, ImageSource.camera)),
          ListTile(leading: const Icon(Icons.photo_library_outlined), title: Text(l.pickPhotoGallery), onTap: () => Navigator.pop(ctx, ImageSource.gallery)),
          const SizedBox(height: Space.md),
        ]));
    if (source == null) return;
    // Resized and compressed on device before upload.
    final file = await ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 82);
    if (file == null) return;
    setState(() => _uploading = true);
    try {
      await ref.read(garageRepositoryProvider).uploadPhoto(widget.v.id, file.path);
      ref
        ..invalidate(vehicleProvider(widget.v.id))
        ..invalidate(garageProvider)
        ..invalidate(dashboardProvider);
      if (mounted) showSuccess(context, l.vehiclePhotoUpdated);
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _delete() async {
    final l = context.l10n;
    final ok = await confirmDialog(context, title: l.garageDeleteTitle, body: l.garageDeleteBody(widget.v.displayName), confirm: l.commonDelete, destructive: true);
    if (!ok || !mounted) return;
    try {
      await ref.read(garageRepositoryProvider).delete(widget.v.id);
      ref
        ..invalidate(garageProvider)
        ..invalidate(dashboardProvider);
      await ref.read(authControllerProvider.notifier).refreshProfile();
      if (!mounted) return;
      showSuccess(context, l.garageVehicleDeleted);
      context.go('/garage');
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Future<void> _activate() async {
    try {
      await ref.read(garageRepositoryProvider).activate(widget.v.id);
      ref
        ..invalidate(garageProvider)
        ..invalidate(dashboardProvider);
      await ref.read(authControllerProvider.notifier).refreshProfile();
      if (mounted) showSuccess(context, context.l10n.commonUpdated);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final v = widget.v;
    final lang = context.lang;
    final isActive = ref.watch(authControllerProvider).profile?.activeVehicleId == v.id;
    final reminders = ref.watch(remindersProvider(v.id));
    final cost = ref.watch(costStatsProvider(v.id));

    return RefreshIndicator(
      onRefresh: () async {
        ref
          ..invalidate(remindersProvider(v.id))
          ..invalidate(costStatsProvider(v.id));
        final _ = await ref.refresh(vehicleProvider(v.id).future);
      },
      child: CustomScrollView(slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 280,
          backgroundColor: c.background,
          actions: [
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_horiz_rounded),
              onSelected: (k) {
                if (k == 'edit') context.push('/vehicles/${v.id}/edit');
                if (k == 'photo') _pickPhoto();
                if (k == 'active') _activate();
                if (k == 'delete') _delete();
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'edit', child: Text(l.commonEdit)),
                PopupMenuItem(value: 'photo', child: Text(v.photoUrl == null ? l.vehiclePhotoAdd : l.vehiclePhotoChange)),
                if (!isActive) PopupMenuItem(value: 'active', child: Text(l.garageMakeActive)),
                PopupMenuItem(value: 'delete', child: Text(l.commonDelete, style: TextStyle(color: c.danger))),
              ],
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Space.gutter, 56, Space.gutter, Space.md),
                child: Stack(children: [
                  VehicleVisual(vehicleId: v.id, photoUrl: v.photoUrl, color: v.color, height: 200),
                  if (_uploading) const Positioned.fill(child: Center(child: CircularProgressIndicator())),
                ]),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Space.gutter, 0, Space.gutter, Space.xxxl),
          sliver: SliverList.list(children: [
            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(v.make.toUpperCase(), style: context.text.labelSmall?.copyWith(color: c.textTertiary)),
                  Text(v.model, style: context.text.displaySmall),
                ]),
              ),
              if (isActive) Pill(l.garageActive, fg: c.brand, bg: c.brandSoft, icon: Icons.star_rounded),
            ]),
            const SizedBox(height: Space.lg),
            Panel(
              onTap: () => showMileageSheet(context, v),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l.vehicleMileage, style: context.text.labelMedium?.copyWith(color: c.textSecondary)),
                    Text(l.commonKm(formatKm(v.mileage, lang)), style: context.text.headlineSmall),
                    Text(l.homeMileageUpdated(relativeTime(l, v.mileageUpdatedAt, lang)), style: context.text.bodySmall?.copyWith(color: v.daysSinceMileageUpdate > 30 ? c.warning : c.textTertiary)),
                  ]),
                ),
                AppButton(label: l.homeUpdate, expand: false, style: AppButtonStyle.secondary, onPressed: () => showMileageSheet(context, v)),
              ]),
            ),
            const SizedBox(height: Space.sm),
            Row(children: [
              Expanded(child: _NavTile(icon: Icons.timeline_rounded, label: l.vehicleMaintenance, onTap: () => context.go('/garage/${v.id}/maintenance'))),
              const SizedBox(width: Space.sm),
              Expanded(child: _NavTile(icon: Icons.event_note_rounded, label: l.vehicleReminders, onTap: () => context.go('/garage/${v.id}/reminders'))),
            ]),
            const SizedBox(height: Space.sm),
            AppButton(label: l.maintenanceAdd, icon: Icons.add_rounded, onPressed: () => context.push('/maintenance/new?vehicleId=${v.id}')),

            SectionHeader(l.vehicleReminders, padding: const EdgeInsets.fromLTRB(0, Space.xl, 0, Space.sm), action: l.commonSeeAll, onAction: () => context.go('/garage/${v.id}/reminders')),
            reminders.when(
              skipLoadingOnRefresh: true,
              data: (s) {
                final items = (s?.reminders ?? const <Reminder>[]).take(3).toList();
                if (items.isEmpty) return Text(l.remindersEmptyBody, style: context.text.bodyMedium?.copyWith(color: c.textSecondary));
                return Column(children: [for (final r in items) Padding(padding: const EdgeInsets.only(bottom: Space.sm), child: ReminderTile(reminder: r, onTap: () => context.go('/garage/${v.id}/reminders')))]);
              },
              loading: () => const Skeleton(height: 80, radius: Radii.md),
              error: (e, _) => ErrorState(error: e, compact: true, onRetry: () => ref.invalidate(remindersProvider(v.id))),
            ),

            SectionHeader(l.vehicleCosts, padding: const EdgeInsets.fromLTRB(0, Space.xl, 0, Space.sm)),
            cost.when(
              skipLoadingOnRefresh: true,
              data: (s) => _CostPanel(stats: s),
              loading: () => const Skeleton(height: 140, radius: Radii.md),
              error: (e, _) => ErrorState(error: e, compact: true, onRetry: () => ref.invalidate(costStatsProvider(v.id))),
            ),

            SectionHeader(l.vehicleDetails, padding: const EdgeInsets.fromLTRB(0, Space.xl, 0, Space.sm)),
            Panel(
              child: Column(children: [
                MetricTile(label: l.vehicleYear, value: '${v.year}'),
                if (v.trim != null) ...[const Divider(height: Space.lg), MetricTile(label: l.vehicleTrim, value: v.trim!)],
                if (v.engine != null) ...[const Divider(height: Space.lg), MetricTile(label: l.vehicleEngine, value: v.engine!)],
                const Divider(height: Space.lg),
                MetricTile(label: l.vehicleFuel, value: fuelLabel(l, v.fuelType)),
                const Divider(height: Space.lg),
                MetricTile(label: l.vehicleTransmission, value: transmissionLabel(l, v.transmission)),
                if (v.color != null) ...[const Divider(height: Space.lg), MetricTile(label: l.vehicleColor, value: v.color!)],
              ]),
            ),
            if (v.plate != null || v.notes != null) ...[
              const SizedBox(height: Space.sm),
              Panel(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Icon(Icons.lock_outline_rounded, size: 14, color: c.textTertiary),
                    const SizedBox(width: 4),
                    Text(l.vehiclePrivate, style: context.text.labelMedium?.copyWith(color: c.textTertiary)),
                  ]),
                  const SizedBox(height: Space.sm),
                  if (v.plate != null) MetricTile(label: l.vehiclePlate, value: v.plate!),
                  if (v.notes != null) ...[
                    if (v.plate != null) const Divider(height: Space.lg),
                    Align(alignment: Alignment.centerLeft, child: Text(v.notes!, style: context.text.bodyMedium)),
                  ],
                ]),
              ),
            ],
            SectionHeader(l.vehicleMileageHistory, padding: const EdgeInsets.fromLTRB(0, Space.xl, 0, Space.sm)),
            _MileageHistory(vehicleId: v.id),
          ]),
        ),
      ]),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Panel(
        onTap: onTap,
        child: Row(children: [
          Icon(icon, color: context.colors.brand, size: 22),
          const SizedBox(width: Space.sm),
          Expanded(child: Text(label, style: context.text.titleSmall, maxLines: 2)),
          Icon(Icons.chevron_right_rounded, color: context.colors.textTertiary),
        ]),
      );
}

class _CostPanel extends StatelessWidget {
  const _CostPanel({required this.stats});
  final CostStats stats;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final lang = context.lang;
    if (stats.recordsWithCost == 0) return Text(l.maintenanceCostEmpty, style: context.text.bodyMedium?.copyWith(color: c.textSecondary));
    final max = stats.byMonth.fold<double>(0, (m, e) => e.$2 > m ? e.$2 : m);
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.maintenanceTotalCost, style: context.text.labelMedium?.copyWith(color: c.textSecondary)),
        Text(formatMoney(stats.total, lang), style: context.text.headlineSmall),
        Text(l.maintenanceCostRecords(stats.recordsWithCost), style: context.text.bodySmall?.copyWith(color: c.textTertiary)),
        const SizedBox(height: Space.md),
        Text(l.maintenanceCostLast12, style: context.text.labelMedium?.copyWith(color: c.textSecondary)),
        const SizedBox(height: Space.xs),
        SizedBox(
          height: 72,
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (final (month, amount) in stats.byMonth)
              Expanded(
                child: Tooltip(
                  message: '${formatMonthYear(DateTime.parse('$month-01'), lang)}: ${formatMoney(amount, lang)}',
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                      Container(
                        height: max == 0 ? 2 : 2 + 50 * amount / max,
                        decoration: BoxDecoration(color: amount > 0 ? c.brand : c.surfaceSunken, borderRadius: BorderRadius.circular(3)),
                      ),
                      const SizedBox(height: 4),
                      Text(formatMonth(DateTime.parse('$month-01'), lang).characters.first, style: context.text.labelSmall?.copyWith(color: c.textTertiary, fontSize: 9)),
                    ]),
                  ),
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}

class _MileageHistory extends ConsumerWidget {
  const _MileageHistory({required this.vehicleId});
  final String vehicleId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final lang = context.lang;
    final history = ref.watch(mileageHistoryProvider(vehicleId));
    String source(String s) => switch (s) {
          'maintenance' => l.mileageSourceMaintenance,
          'correction' => l.mileageSourceCorrection,
          'initial' => l.mileageSourceInitial,
          'demo' => l.mileageSourceDemo,
          _ => l.mileageSourceManual,
        };
    return history.when(
      data: (items) => Panel(
        padding: const EdgeInsets.symmetric(vertical: Space.xs),
        child: Column(children: [
          for (final (i, e) in items.take(8).indexed) ...[
            if (i > 0) Divider(indent: Space.md, endIndent: Space.md, color: c.border),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
              child: Row(children: [
                Expanded(child: Text(formatDate(e.recordedAt, lang), style: context.text.bodyMedium)),
                Text(source(e.source), style: context.text.bodySmall?.copyWith(color: e.source == 'correction' ? c.warning : c.textTertiary)),
                const SizedBox(width: Space.md),
                Text(l.commonKm(formatKm(e.mileage, lang)), style: context.text.titleSmall),
              ]),
            ),
          ],
        ]),
      ),
      loading: () => const Skeleton(height: 120, radius: Radii.md),
      error: (e, _) => ErrorState(error: e, compact: true, onRetry: () => ref.invalidate(mileageHistoryProvider(vehicleId))),
    );
  }
}
