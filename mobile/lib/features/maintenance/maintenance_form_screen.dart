import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/errors/app_exception.dart';
import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/utils/json.dart';
import '../../core/utils/labels.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/surfaces.dart';
import '../dashboard/data/dashboard_repository.dart';
import '../garage/data/garage_repository.dart';
import '../garage/data/vehicle.dart';
import '../reminders/reminders_screen.dart';
import 'data/maintenance_models.dart';
import 'data/maintenance_repository.dart';

class MaintenanceFormScreen extends ConsumerStatefulWidget {
  const MaintenanceFormScreen({super.key, this.vehicleId, this.categoryId, this.editId});
  final String? vehicleId;
  final String? categoryId;
  final String? editId;
  @override
  ConsumerState<MaintenanceFormScreen> createState() => _MaintenanceFormScreenState();
}

class _MaintenanceFormScreenState extends ConsumerState<MaintenanceFormScreen> {
  final _form = GlobalKey<FormState>();
  String? _vehicleId;
  String? _categoryId;
  DateTime _date = DateTime.now();
  DateTime? _nextDate;
  final _mileage = TextEditingController();
  final _service = TextEditingController();
  final _cost = TextEditingController();
  final _notes = TextEditingController();
  final _nextKm = TextEditingController();
  String? _documentUrl;
  bool _uploading = false;
  bool _saving = false;
  bool _loaded = false;
  String? _categoryError;

  bool get _editing => widget.editId != null;

  @override
  void initState() {
    super.initState();
    _vehicleId = widget.vehicleId;
    _categoryId = widget.categoryId;
  }

  @override
  void dispose() {
    for (final c in [_mileage, _service, _cost, _notes, _nextKm]) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(MaintenanceRecord r) {
    if (_loaded) return;
    _loaded = true;
    _vehicleId = r.vehicleId;
    _categoryId = r.categoryId;
    _date = r.date;
    _mileage.text = '${r.mileage}';
    _service.text = r.serviceName ?? '';
    _cost.text = r.cost == null ? '' : (r.cost! % 1 == 0 ? r.cost!.toInt().toString() : r.cost!.toString());
    _notes.text = r.notes ?? '';
    _nextKm.text = r.nextDueMileage?.toString() ?? '';
    _nextDate = r.nextDueDate;
    _documentUrl = r.documentUrl;
  }

  Json _payload() => {
        if (!_editing) 'vehicleId': _vehicleId,
        'categoryId': _categoryId,
        'date': isoDay(_date),
        'mileage': parseIntLoose(_mileage.text),
        'serviceName': _service.text.trim().isEmpty ? null : _service.text.trim(),
        'cost': parseDecimal(_cost.text),
        'notes': _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        'documentUrl': _documentUrl,
        'nextDueDate': _nextDate == null ? null : isoDay(_nextDate!),
        'nextDueMileage': parseIntLoose(_nextKm.text),
      };

  Future<void> _save({bool force = false}) async {
    final l = context.l10n;
    setState(() => _categoryError = _categoryId == null ? l.validationRequired : null);
    if (!_form.currentState!.validate() || _categoryId == null || _vehicleId == null) return;
    setState(() => _saving = true);
    final repo = ref.read(maintenanceRepositoryProvider);
    try {
      final rec = _editing ? await repo.update(widget.editId!, _payload()) : await repo.create({..._payload(), if (force) 'force': true});
      ref
        ..invalidate(remindersProvider(_vehicleId!))
        ..invalidate(dashboardProvider)
        ..invalidate(costStatsProvider(_vehicleId!))
        ..invalidate(vehicleProvider(_vehicleId!))
        ..invalidate(garageProvider)
        ..invalidate(mileageHistoryProvider(_vehicleId!));
      if (_editing) ref.invalidate(recordProvider(widget.editId!));
      if (!mounted) return;
      showSuccess(context, l.maintenanceSaved);
      if (rec.warnings.contains('MILEAGE_ORDER_INCONSISTENT')) showError(context, l.maintenanceWarnOrder);
      // Offer a reminder when this category is not tracked yet.
      if (!_editing) {
        final plans = await repo.plans(_vehicleId!);
        if (!mounted) return;
        final tracked = plans.any((p) => p.categoryId == _categoryId);
        context.pop();
        if (!tracked) {
          final cat = (ref.read(categoriesProvider).valueOrNull ?? []).where((c) => c.id == _categoryId).firstOrNull;
          if (cat != null && (cat.suggestedIntervalKm != null || cat.suggestedIntervalMonths != null)) {
            final ctx = rootContextOf(context);
            if (ctx != null && ctx.mounted) await showPlanEditor(ctx, ref, vehicleId: _vehicleId!, categoryId: _categoryId);
          }
        }
      } else {
        context.pop();
      }
    } on AppException catch (e) {
      if (!mounted) return;
      if (e.hasDetail('DUPLICATE_RECORD')) {
        final again = await confirmDialog(context, title: l.maintenanceNewTitle, body: l.errorDuplicateRecord, confirm: l.maintenanceSaveAnyway);
        if (again) return _save(force: true);
      } else {
        showError(context, e);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickDocument() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 2000, imageQuality: 85);
    if (file == null) return;
    setState(() => _uploading = true);
    try {
      final url = await ref.read(maintenanceRepositoryProvider).uploadDocument(file.path);
      setState(() => _documentUrl = url);
      if (mounted) showSuccess(context, context.l10n.maintenanceDocumentAttached);
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _pickCategory(List<MaintenanceCategory> cats) async {
    final l = context.l10n;
    final lang = context.lang;
    final id = await showAppSheet<String>(context, builder: (ctx) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SheetHeader(title: l.maintenanceCategory),
          for (final c in cats)
            ListTile(
              leading: Icon(categoryIcon(c.key)),
              title: Text(c.label.of(lang)),
              trailing: c.id == _categoryId ? Icon(Icons.check_rounded, color: ctx.colors.brand) : null,
              onTap: () => Navigator.pop(ctx, c.id),
            ),
          ListTile(leading: const Icon(Icons.add_rounded), title: Text(l.maintenanceCustomCategory), onTap: () => Navigator.pop(ctx, '__new__')),
          const SizedBox(height: Space.md),
        ]));
    if (id == null || !mounted) return;
    if (id == '__new__') {
      final ctrl = TextEditingController();
      final name = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.maintenanceCustomCategory),
          content: TextField(controller: ctrl, autofocus: true, maxLength: 40, decoration: InputDecoration(labelText: l.maintenanceCustomCategoryLabel)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.commonCancel)),
            TextButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: Text(l.commonSave)),
          ],
        ),
      );
      ctrl.dispose();
      if (name == null || name.length < 2) return;
      try {
        final created = await ref.read(maintenanceRepositoryProvider).createCategory(name);
        ref.invalidate(categoriesProvider);
        setState(() => _categoryId = created.id);
      } catch (e) {
        if (mounted) showError(context, e);
      }
    } else {
      setState(() {
        _categoryId = id;
        _categoryError = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (_editing) {
      final rec = ref.watch(recordProvider(widget.editId!));
      return Scaffold(
        appBar: AppBar(title: Text(l.maintenanceEditTitle)),
        body: AsyncBody<MaintenanceRecord>(value: rec, onRetry: () => ref.invalidate(recordProvider(widget.editId!)), data: (r) {
          _fill(r);
          return _body(context, null);
        }),
      );
    }
    final garage = ref.watch(garageProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.maintenanceNewTitle)),
      body: AsyncBody<GarageState>(
        value: garage,
        onRetry: () => ref.invalidate(garageProvider),
        data: (g) {
          if (g.vehicles.isEmpty) return EmptyState(icon: Icons.garage_rounded, title: l.garageEmpty, action: l.garageAdd, onAction: () => context.push('/vehicles/new'));
          _vehicleId ??= g.active?.id;
          if (_mileage.text.isEmpty) {
            final v = g.vehicles.where((x) => x.id == _vehicleId).firstOrNull;
            if (v != null) _mileage.text = '${v.mileage}';
          }
          return _body(context, g.vehicles);
        },
      ),
    );
  }

  Widget _body(BuildContext context, List<Vehicle>? vehicles) {
    final l = context.l10n;
    final c = context.colors;
    final lang = context.lang;
    final v = Validators(l);
    final cats = ref.watch(categoriesProvider).valueOrNull ?? const <MaintenanceCategory>[];
    final cat = cats.where((x) => x.id == _categoryId).firstOrNull;
    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(Space.gutter, Space.xs, Space.gutter, Space.xxxl),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          if (vehicles != null && vehicles.length > 1) ...[
            Text(l.composeVehicle, style: context.text.labelLarge),
            const SizedBox(height: Space.xs),
            Wrap(spacing: Space.xs, runSpacing: Space.xs, children: [
              for (final x in vehicles)
                ChoiceChip(label: Text(x.displayName), selected: _vehicleId == x.id, onSelected: (_) => setState(() {
                      _vehicleId = x.id;
                      _mileage.text = '${x.mileage}';
                    })),
            ]),
            const SizedBox(height: Space.lg),
          ],
          Panel(
            onTap: () => _pickCategory(cats),
            border: _categoryError != null,
            child: Row(children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: c.brandSoft, borderRadius: BorderRadius.circular(Radii.sm)),
                child: Icon(categoryIcon(cat?.key ?? 'custom'), color: c.brand),
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.maintenanceCategory, style: context.text.labelMedium?.copyWith(color: c.textSecondary)),
                  Text(cat?.label.of(lang) ?? '—', style: context.text.titleMedium),
                ]),
              ),
              Icon(Icons.expand_more_rounded, color: c.textTertiary),
            ]),
          ),
          if (_categoryError != null) Padding(padding: const EdgeInsets.fromLTRB(Space.md, Space.xxs, 0, 0), child: Text(_categoryError!, style: context.text.bodySmall?.copyWith(color: c.danger))),
          const SizedBox(height: Space.md),
          Row(children: [
            Expanded(
              child: _DateField(
                label: l.maintenanceDate,
                value: _date,
                last: DateTime.now(),
                onChanged: (d) => setState(() => _date = d!),
              ),
            ),
            const SizedBox(width: Space.sm),
            Expanded(
              child: TextFormField(
                controller: _mileage,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(7)],
                validator: v.mileage,
                decoration: InputDecoration(labelText: l.maintenanceMileage, suffixText: 'km'),
              ),
            ),
          ]),
          const SizedBox(height: Space.md),
          TextFormField(controller: _service, maxLength: 80, decoration: InputDecoration(labelText: '${l.maintenanceService} (${l.commonOptional})', hintText: l.maintenanceServiceHint, counterText: '')),
          const SizedBox(height: Space.md),
          TextFormField(
            controller: _cost,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: v.decimal,
            decoration: InputDecoration(labelText: '${l.maintenanceCost} (${l.commonOptional})', suffixText: '₺'),
          ),
          const SizedBox(height: Space.md),
          TextFormField(controller: _notes, maxLines: 3, maxLength: 1000, decoration: InputDecoration(labelText: '${l.maintenanceNotes} (${l.commonOptional})')),
          const SizedBox(height: Space.sm),
          OutlinedButton.icon(
            onPressed: _uploading ? null : _pickDocument,
            icon: _uploading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : Icon(_documentUrl == null ? Icons.attach_file_rounded : Icons.check_circle_rounded, color: _documentUrl == null ? null : c.success),
            label: Text(_documentUrl == null ? l.maintenanceDocumentAdd : l.maintenanceDocumentAttached),
          ),
          SectionHeader(l.maintenanceNextDue, padding: const EdgeInsets.only(top: Space.xl, bottom: Space.xxs)),
          Text(l.maintenanceNextDueHint, style: context.text.bodySmall?.copyWith(color: c.textTertiary)),
          const SizedBox(height: Space.sm),
          Row(children: [
            Expanded(child: _DateField(label: l.maintenanceNextDate, value: _nextDate, first: _date.add(const Duration(days: 1)), last: DateTime.now().add(const Duration(days: 365 * 10)), onChanged: (d) => setState(() => _nextDate = d), clearable: true)),
            const SizedBox(width: Space.sm),
            Expanded(
              child: TextFormField(
                controller: _nextKm,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(7)],
                validator: (s) {
                  final e = v.mileage(s, optional: true);
                  if (e != null) return e;
                  final n = parseIntLoose(s ?? '');
                  final m = parseIntLoose(_mileage.text);
                  if (n != null && m != null && n <= m) return l.validationMileageRange;
                  return null;
                },
                decoration: InputDecoration(labelText: l.maintenanceNextMileage, suffixText: 'km'),
              ),
            ),
          ]),
          const SizedBox(height: Space.xl),
          AppButton(label: l.commonSave, loading: _saving, onPressed: () => _save()),
        ],
      ),
    );
  }
}

/// Returns a context that survives this route being popped (for follow-up sheets).
BuildContext? rootContextOf(BuildContext context) => Navigator.of(context, rootNavigator: true).context;

class _DateField extends StatelessWidget {
  const _DateField({required this.label, required this.value, required this.onChanged, required this.last, this.first, this.clearable = false});
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final DateTime last;
  final DateTime? first;
  final bool clearable;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    return InkWell(
      borderRadius: BorderRadius.circular(Radii.sm),
      onTap: () async {
        final firstDate = first ?? DateTime(1990);
        final init = value ?? (firstDate.isAfter(DateTime.now()) ? firstDate : DateTime.now());
        final d = await showDatePicker(context: context, firstDate: firstDate, lastDate: last, initialDate: init.isAfter(last) ? last : (init.isBefore(firstDate) ? firstDate : init));
        if (d != null) onChanged(d);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: clearable && value != null ? IconButton(icon: const Icon(Icons.close_rounded, size: 18), onPressed: () => onChanged(null)) : const Icon(Icons.event_rounded, size: 18),
        ),
        child: Text(value == null ? '—' : formatDate(value!, lang), style: context.text.bodyLarge),
      ),
    );
  }
}
