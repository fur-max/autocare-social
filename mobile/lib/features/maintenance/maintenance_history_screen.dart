import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/utils/json.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/states.dart';
import 'data/maintenance_models.dart';
import 'data/maintenance_repository.dart';
import 'record_tile.dart';

/// Paginated, filterable maintenance timeline for one vehicle.
class MaintenanceHistoryScreen extends ConsumerStatefulWidget {
  const MaintenanceHistoryScreen({super.key, required this.vehicleId});
  final String vehicleId;
  @override
  ConsumerState<MaintenanceHistoryScreen> createState() => _MaintenanceHistoryScreenState();
}

class _MaintenanceHistoryScreenState extends ConsumerState<MaintenanceHistoryScreen> {
  late MaintenanceFilter _filter = MaintenanceFilter(vehicleId: widget.vehicleId);
  final List<MaintenanceRecord> _items = [];
  String? _cursor;
  bool _loading = true;
  bool _loadingMore = false;
  bool _fromCache = false;
  Object? _error;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _load(reset: true);
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 400) _load();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load({bool reset = false}) async {
    if (!reset && (_loadingMore || _cursor == null)) return;
    setState(() {
      if (reset) {
        _loading = true;
        _error = null;
      } else {
        _loadingMore = true;
      }
    });
    try {
      final page = await ref.read(maintenanceRepositoryProvider).records(_filter, cursor: reset ? null : _cursor);
      setState(() {
        if (reset) _items.clear();
        _items.addAll(page.items);
        _cursor = page.nextCursor;
        _fromCache = page.fromCache;
      });
    } catch (e) {
      if (reset) {
        setState(() => _error = e);
      } else if (mounted) {
        showError(context, e);
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadingMore = false;
        });
      }
    }
  }

  Future<void> _openFilter(List<MaintenanceCategory> cats) async {
    final res = await showAppSheet<MaintenanceFilter>(context, builder: (_) => _FilterSheet(filter: _filter, categories: cats));
    if (res != null) {
      _filter = res;
      await _load(reset: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final cats = ref.watch(categoriesProvider).valueOrNull ?? const <MaintenanceCategory>[];
    final byId = {for (final x in cats) x.id: x};
    return Scaffold(
      appBar: AppBar(
        title: Text(l.maintenanceTitle),
        actions: [
          IconAction(icon: _filter.isActive ? Icons.filter_alt_rounded : Icons.filter_alt_outlined, tooltip: l.maintenanceFilter, badge: _filter.isActive ? 1 : 0, onPressed: () => _openFilter(cats)),
          const SizedBox(width: Space.xs),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await context.push('/maintenance/new?vehicleId=${widget.vehicleId}');
          if (mounted) await _load(reset: true);
        },
        backgroundColor: c.brand,
        foregroundColor: c.onBrand,
        icon: const Icon(Icons.add_rounded),
        label: Text(l.maintenanceAdd),
      ),
      body: RefreshIndicator(
        onRefresh: () => _load(reset: true),
        child: Builder(builder: (_) {
          if (_loading) return const SkeletonList(count: 6);
          if (_error != null) return ListView(children: [ErrorState(error: _error!, onRetry: () => _load(reset: true))]);
          if (_items.isEmpty) {
            return ListView(children: [
              EmptyState(
                icon: Icons.timeline_rounded,
                title: _filter.isActive ? l.maintenanceFilterNoResults : l.maintenanceEmpty,
                body: _filter.isActive ? null : l.maintenanceEmptyBody,
                action: _filter.isActive ? l.commonClear : null,
                onAction: _filter.isActive
                    ? () {
                        _filter = _filter.copyWith(clear: true);
                        _load(reset: true);
                      }
                    : null,
              ),
            ]);
          }
          // Group by year for orientation in long histories.
          final rows = <Widget>[if (_fromCache) const OfflineBanner()];
          int? year;
          for (var i = 0; i < _items.length; i++) {
            final r = _items[i];
            if (r.date.year != year) {
              year = r.date.year;
              rows.add(Padding(padding: const EdgeInsets.fromLTRB(Space.gutter, Space.lg, Space.gutter, Space.xs), child: Text('$year', style: context.text.titleLarge)));
            }
            rows.add(RecordTimelineTile(
              record: r,
              category: byId[r.categoryId],
              isFirst: i == 0 || _items[i - 1].date.year != r.date.year,
              isLast: i == _items.length - 1 || _items[i + 1].date.year != r.date.year,
              onTap: () async {
                await context.push('/maintenance/${r.id}');
                if (mounted) await _load(reset: true);
              },
            ));
          }
          if (_loadingMore) rows.add(const Padding(padding: EdgeInsets.all(Space.lg), child: Center(child: CircularProgressIndicator())));
          rows.add(const SizedBox(height: 96));
          return ListView(controller: _scroll, children: rows);
        }),
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.filter, required this.categories});
  final MaintenanceFilter filter;
  final List<MaintenanceCategory> categories;
  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String? _cat = widget.filter.categoryId;
  late DateTimeRange? _range = widget.filter.from != null && widget.filter.to != null ? DateTimeRange(start: widget.filter.from!, end: widget.filter.to!) : null;
  late final _min = TextEditingController(text: widget.filter.minMileage?.toString() ?? '');
  late final _max = TextEditingController(text: widget.filter.maxMileage?.toString() ?? '');

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, Space.lg),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SheetHeader(title: l.maintenanceFilter),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.gutter),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.maintenanceFilterCategory, style: context.text.labelLarge),
            const SizedBox(height: Space.xs),
            Wrap(spacing: Space.xs, runSpacing: Space.xs, children: [
              ChoiceChip(label: Text(l.commonAll), selected: _cat == null, onSelected: (_) => setState(() => _cat = null)),
              for (final c in widget.categories) ChoiceChip(label: Text(c.label.of(lang)), selected: _cat == c.id, onSelected: (_) => setState(() => _cat = c.id)),
            ]),
            const SizedBox(height: Space.lg),
            Text(l.maintenanceFilterDate, style: context.text.labelLarge),
            const SizedBox(height: Space.xs),
            OutlinedButton.icon(
              icon: const Icon(Icons.date_range_rounded),
              label: Text(_range == null ? l.commonAll : '${formatDate(_range!.start, lang)} – ${formatDate(_range!.end, lang)}'),
              onPressed: () async {
                final r = await showDateRangePicker(context: context, firstDate: DateTime(1990), lastDate: DateTime.now(), initialDateRange: _range);
                if (r != null) setState(() => _range = r);
              },
            ),
            const SizedBox(height: Space.lg),
            Text(l.maintenanceFilterMileage, style: context.text.labelLarge),
            const SizedBox(height: Space.xs),
            Row(children: [
              Expanded(child: TextField(controller: _min, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: l.maintenanceFilterMin, suffixText: 'km'))),
              const SizedBox(width: Space.sm),
              Expanded(child: TextField(controller: _max, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: l.maintenanceFilterMax, suffixText: 'km'))),
            ]),
            const SizedBox(height: Space.xl),
            Row(children: [
              Expanded(child: AppButton(label: l.commonClear, style: AppButtonStyle.secondary, onPressed: () => Navigator.pop(context, widget.filter.copyWith(clear: true)))),
              const SizedBox(width: Space.sm),
              Expanded(
                child: AppButton(
                  label: l.commonApply,
                  onPressed: () => Navigator.pop(
                    context,
                    MaintenanceFilter(
                      vehicleId: widget.filter.vehicleId,
                      categoryId: _cat,
                      from: _range?.start,
                      to: _range?.end,
                      minMileage: parseIntLoose(_min.text),
                      maxMileage: parseIntLoose(_max.text),
                    ),
                  ),
                ),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }
}

/// Exposed for reuse by other screens' JSON building.
Json filterToJson(MaintenanceFilter f) => f.toQuery().map((k, v) => MapEntry(k, v));
