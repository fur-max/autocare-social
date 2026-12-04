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
import '../../core/widgets/states.dart';
import '../../core/widgets/surfaces.dart';
import 'data/garage_repository.dart';

class GarageScreen extends ConsumerWidget {
  const GarageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final garage = ref.watch(garageProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.garageTitle, style: context.text.headlineSmall),
        actions: [IconAction(icon: Icons.add_rounded, tooltip: l.garageAdd, onPressed: () => context.push('/vehicles/new')), const SizedBox(width: Space.xs)],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(garageProvider.future),
        child: AsyncBody<GarageState>(
          value: garage,
          onRetry: () => ref.invalidate(garageProvider),
          loading: const SkeletonList(count: 3, itemHeight: 240),
          data: (g) {
            if (g.vehicles.isEmpty) {
              return ListView(children: [
                const SizedBox(height: Space.xxl),
                EmptyState(icon: Icons.directions_car_filled_rounded, title: l.garageEmpty, body: l.garageEmptyBody, action: l.garageAdd, onAction: () => context.push('/vehicles/new')),
              ]);
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(Space.gutter, Space.xs, Space.gutter, Space.xxxl),
              itemCount: g.vehicles.length,
              separatorBuilder: (_, __) => const SizedBox(height: Space.md),
              itemBuilder: (_, i) {
                final v = g.vehicles[i];
                final active = v.id == g.active?.id;
                return EntranceFade(
                  index: i,
                  child: Panel(
                    padding: EdgeInsets.zero,
                    onTap: () => context.go('/garage/${v.id}'),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Stack(children: [
                        VehicleVisual(vehicleId: v.id, photoUrl: v.photoUrl, color: v.color, height: 170),
                        if (active)
                          Positioned(top: Space.sm, left: Space.sm, child: Pill(l.garageActive, fg: c.onBrand, bg: c.brand, icon: Icons.star_rounded, dense: true)),
                      ]),
                      Padding(
                        padding: const EdgeInsets.all(Space.md),
                        child: Row(children: [
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(v.displayName, style: context.text.titleLarge),
                              const SizedBox(height: 2),
                              Text(
                                [
                                  '${v.year}',
                                  if (v.engine != null) v.engine!,
                                  fuelLabel(l, v.fuelType),
                                  transmissionLabel(l, v.transmission),
                                ].join(' · '),
                                style: context.text.bodySmall?.copyWith(color: c.textSecondary),
                              ),
                            ]),
                          ),
                          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                            Text(formatKm(v.mileage, context.lang), style: context.text.titleMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
                            Text('km', style: context.text.labelSmall?.copyWith(color: c.textTertiary)),
                          ]),
                        ]),
                      ),
                    ]),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
