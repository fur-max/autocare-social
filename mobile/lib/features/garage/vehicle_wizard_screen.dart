import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/utils/json.dart';
import '../../core/utils/labels.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/surfaces.dart';
import '../authentication/auth_controller.dart';
import '../dashboard/data/dashboard_repository.dart';
import 'data/garage_repository.dart';
import 'data/vehicle.dart';

/// Vehicle draft shared by the wizard steps.
class _Draft {
  String? catalogModelId;
  String make = '';
  String model = '';
  String bodyType = 'hatchback';
  CatalogModel? catalog;
  int? year;
  String? trim;
  String? engine;
  String fuelType = 'gasoline';
  String transmission = 'manual';
  String? color;
  int? mileage;
  String? plate;
  String? notes;
  String? photoPath;

  Json toJson({bool includeMileage = true}) => {
        'catalogModelId': catalogModelId,
        'make': make.trim(),
        'model': model.trim(),
        'year': year,
        'trim': trim,
        'engine': engine,
        'fuelType': fuelType,
        'transmission': transmission,
        'color': color,
        if (includeMileage) 'mileage': mileage,
        'plate': plate,
        'notes': notes,
      };
}

class VehicleWizardScreen extends ConsumerStatefulWidget {
  const VehicleWizardScreen({super.key, this.editId});
  final String? editId;
  @override
  ConsumerState<VehicleWizardScreen> createState() => _VehicleWizardScreenState();
}

class _VehicleWizardScreenState extends ConsumerState<VehicleWizardScreen> {
  final _draft = _Draft();
  int _step = 0;
  bool _saving = false;
  bool _loadedEdit = false;
  final _specsForm = GlobalKey<FormState>();
  final _mileageForm = GlobalKey<FormState>();
  final _editForm = GlobalKey<FormState>();

  bool get _editing => widget.editId != null;

  void _go(int step) {
    FocusScope.of(context).unfocus();
    setState(() => _step = step);
  }

  void _loadEdit(Vehicle v) {
    if (_loadedEdit) return;
    _loadedEdit = true;
    _draft
      ..make = v.make
      ..model = v.model
      ..catalogModelId = v.catalogModelId
      ..year = v.year
      ..trim = v.trim
      ..engine = v.engine
      ..fuelType = v.fuelType
      ..transmission = v.transmission
      ..color = v.color
      ..plate = v.plate
      ..notes = v.notes;
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final l = context.l10n;
    final repo = ref.read(garageRepositoryProvider);
    try {
      if (_editing) {
        await repo.update(widget.editId!, _draft.toJson(includeMileage: false));
        ref.invalidate(vehicleProvider(widget.editId!));
      } else {
        final v = await repo.create(_draft.toJson());
        if (_draft.photoPath != null) {
          try {
            await repo.uploadPhoto(v.id, _draft.photoPath!);
          } catch (e) {
            if (mounted) showError(context, e);
          }
        }
        await ref.read(authControllerProvider.notifier).refreshProfile();
      }
      ref
        ..invalidate(garageProvider)
        ..invalidate(dashboardProvider);
      if (!mounted) return;
      showSuccess(context, _editing ? l.commonSaved : l.wizardSaved);
      context.pop();
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (_editing) {
      final v = ref.watch(vehicleProvider(widget.editId!));
      return Scaffold(
        appBar: AppBar(title: Text(l.wizardEditTitle)),
        body: AsyncBody<Vehicle>(
          value: v,
          onRetry: () => ref.invalidate(vehicleProvider(widget.editId!)),
          data: (vehicle) {
            _loadEdit(vehicle);
            return Form(
              key: _editForm,
              child: ListView(padding: const EdgeInsets.all(Space.gutter), children: [
                _ManualMakeModel(draft: _draft),
                const SizedBox(height: Space.md),
                _SpecsFields(draft: _draft, onChanged: () => setState(() {})),
                const SizedBox(height: Space.md),
                _PrivateFields(draft: _draft),
                const SizedBox(height: Space.xl),
                AppButton(label: l.commonSave, loading: _saving, onPressed: () {
                  if (_editForm.currentState!.validate()) _save();
                }),
              ]),
            );
          },
        ),
      );
    }

    final titles = [l.wizardStepMake, l.wizardStepModel, l.wizardStepSpecs, l.wizardStepMileage, l.wizardStepSummary];
    final steps = <Widget>[
      _MakeStep(onPicked: (make) {
        _draft
          ..make = make
          ..model = ''
          ..catalog = null
          ..catalogModelId = null;
        _go(1);
      }),
      _ModelStep(make: _draft.make, onPicked: (m, manual) {
        _draft
          ..model = manual ?? m!.model
          ..catalog = m
          ..catalogModelId = m?.id
          ..bodyType = m?.bodyType ?? 'hatchback';
        if (m != null) {
          if (m.fuelTypes.isNotEmpty) _draft.fuelType = m.fuelTypes.first;
          if (m.transmissions.isNotEmpty) _draft.transmission = m.transmissions.first;
        }
        _go(2);
      }),
      Form(
        key: _specsForm,
        child: ListView(padding: const EdgeInsets.all(Space.gutter), children: [
          Text(l.wizardSpecsTitle, style: context.text.headlineMedium),
          const SizedBox(height: Space.lg),
          _SpecsFields(draft: _draft, onChanged: () => setState(() {})),
        ]),
      ),
      Form(
        key: _mileageForm,
        child: ListView(padding: const EdgeInsets.all(Space.gutter), children: [
          Text(l.wizardMileageTitle, style: context.text.headlineMedium),
          const SizedBox(height: Space.xs),
          Text(l.wizardMileageBody, style: context.text.bodyMedium?.copyWith(color: context.colors.textSecondary)),
          const SizedBox(height: Space.xl),
          TextFormField(
            initialValue: _draft.mileage?.toString(),
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(7)],
            textAlign: TextAlign.center,
            style: context.text.displaySmall,
            validator: Validators(l).mileage,
            onChanged: (s) => _draft.mileage = parseIntLoose(s),
            decoration: const InputDecoration(suffixText: 'km', hintText: '0'),
          ),
        ]),
      ),
      _SummaryStep(draft: _draft, onChanged: () => setState(() {})),
    ];

    VoidCallback? next;
    if (_step == 2) {
      next = () {
        if (_specsForm.currentState!.validate()) _go(3);
      };
    } else if (_step == 3) {
      next = () {
        if (_mileageForm.currentState!.validate()) _go(4);
      };
    }

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(_step - 1);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(icon: Icon(_step == 0 ? Icons.close_rounded : Icons.arrow_back_rounded), onPressed: () => _step == 0 ? context.pop() : _go(_step - 1)),
          title: Text(titles[_step]),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.gutter),
              child: Row(children: [
                for (var i = 0; i < steps.length; i++)
                  Expanded(
                    child: AnimatedContainer(
                      duration: Motion.medium,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      height: 4,
                      decoration: BoxDecoration(color: i <= _step ? context.colors.brand : context.colors.border, borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
              ]),
            ),
          ),
        ),
        body: SafeArea(
          child: Column(children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: context.reduceMotion ? Duration.zero : Motion.medium,
                switchInCurve: Motion.emphasized,
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(position: Tween(begin: const Offset(0.06, 0), end: Offset.zero).animate(a), child: child),
                ),
                child: KeyedSubtree(key: ValueKey(_step), child: steps[_step]),
              ),
            ),
            if (_step >= 2)
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.gutter, Space.sm, Space.gutter, Space.md),
                child: _step == 4 ? AppButton(label: l.wizardSave, loading: _saving, onPressed: _save) : AppButton(label: l.commonContinue, onPressed: next),
              ),
          ]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- step 1: make
class _MakeStep extends ConsumerStatefulWidget {
  const _MakeStep({required this.onPicked});
  final ValueChanged<String> onPicked;
  @override
  ConsumerState<_MakeStep> createState() => _MakeStepState();
}

class _MakeStepState extends ConsumerState<_MakeStep> {
  String _q = '';
  bool _manual = false;
  final _manualCtrl = TextEditingController();

  @override
  void dispose() {
    _manualCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final makes = ref.watch(catalogMakesProvider);
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(Space.gutter, Space.md, Space.gutter, Space.sm),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.wizardMakeTitle, style: context.text.headlineMedium),
          const SizedBox(height: Space.md),
          TextField(
            onChanged: (s) => setState(() => _q = s.toLowerCase()),
            decoration: InputDecoration(hintText: l.wizardSearchMake, prefixIcon: const Icon(Icons.search_rounded)),
          ),
        ]),
      ),
      Expanded(
        child: AsyncBody(
          value: makes,
          onRetry: () => ref.invalidate(catalogMakesProvider),
          data: (List<CatalogMake> list) {
            final filtered = list.where((m) => m.make.toLowerCase().contains(_q)).toList();
            return ListView(padding: const EdgeInsets.fromLTRB(Space.gutter, 0, Space.gutter, Space.xl), children: [
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: Space.sm,
                crossAxisSpacing: Space.sm,
                childAspectRatio: 1.35,
                children: [
                  for (final m in filtered)
                    Panel(
                      onTap: () => widget.onPicked(m.make),
                      padding: const EdgeInsets.all(Space.sm),
                      child: Center(child: Text(m.make, textAlign: TextAlign.center, style: context.text.titleSmall, maxLines: 2)),
                    ),
                ],
              ),
              const SizedBox(height: Space.lg),
              if (!_manual)
                TextButton.icon(onPressed: () => setState(() => _manual = true), icon: const Icon(Icons.edit_outlined), label: Text(l.wizardManualMake))
              else
                Row(children: [
                  Expanded(child: TextField(controller: _manualCtrl, autofocus: true, textCapitalization: TextCapitalization.words, decoration: InputDecoration(labelText: l.wizardMakeLabel))),
                  const SizedBox(width: Space.sm),
                  AppButton(label: l.commonNext, expand: false, onPressed: () {
                    if (_manualCtrl.text.trim().isNotEmpty) widget.onPicked(_manualCtrl.text.trim());
                  }),
                ]),
              const SizedBox(height: Space.md),
              Text(l.wizardCatalogNote, style: context.text.bodySmall?.copyWith(color: c.textTertiary)),
            ]);
          },
        ),
      ),
    ]);
  }
}

// ---------------------------------------------------------------- step 2: model
class _ModelStep extends ConsumerStatefulWidget {
  const _ModelStep({required this.make, required this.onPicked});
  final String make;
  final void Function(CatalogModel? model, String? manual) onPicked;
  @override
  ConsumerState<_ModelStep> createState() => _ModelStepState();
}

class _ModelStepState extends ConsumerState<_ModelStep> {
  String _q = '';
  final _manualCtrl = TextEditingController();

  @override
  void dispose() {
    _manualCtrl.dispose();
    super.dispose();
  }

  Widget _manualField(AppLocalizations l) => Row(children: [
        Expanded(child: TextField(controller: _manualCtrl, textCapitalization: TextCapitalization.words, decoration: InputDecoration(labelText: l.wizardModelLabel))),
        const SizedBox(width: Space.sm),
        AppButton(label: l.commonNext, expand: false, onPressed: () {
          if (_manualCtrl.text.trim().isNotEmpty) widget.onPicked(null, _manualCtrl.text.trim());
        }),
      ]);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final models = ref.watch(catalogModelsProvider(widget.make));
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(Space.gutter, Space.md, Space.gutter, Space.sm),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.make.toUpperCase(), style: context.text.labelSmall?.copyWith(color: c.textTertiary)),
          Text(l.wizardModelTitle, style: context.text.headlineMedium),
          const SizedBox(height: Space.md),
          TextField(onChanged: (s) => setState(() => _q = s.toLowerCase()), decoration: InputDecoration(hintText: l.wizardSearchModel, prefixIcon: const Icon(Icons.search_rounded))),
        ]),
      ),
      Expanded(
        child: AsyncBody(
          value: models,
          onRetry: () => ref.invalidate(catalogModelsProvider(widget.make)),
          data: (List<CatalogModel> list) {
            final filtered = list.where((m) => m.model.toLowerCase().contains(_q)).toList();
            return ListView(padding: const EdgeInsets.fromLTRB(Space.gutter, 0, Space.gutter, Space.xl), children: [
              for (final m in filtered)
                Padding(
                  padding: const EdgeInsets.only(bottom: Space.sm),
                  child: Panel(
                    onTap: () => widget.onPicked(m, null),
                    child: Row(children: [
                      SizedBox(width: 72, child: CarIllustration(tint: c.textTertiary, bodyStyle: m.bodyType)),
                      const SizedBox(width: Space.md),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(m.model, style: context.text.titleMedium),
                          Text('${m.yearFrom}–${m.yearTo ?? ''} · ${m.engines.take(3).join(', ')}', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.bodySmall?.copyWith(color: c.textSecondary)),
                        ]),
                      ),
                      Icon(Icons.chevron_right_rounded, color: c.textTertiary),
                    ]),
                  ),
                ),
              const SizedBox(height: Space.md),
              Text(l.wizardManualModel, style: context.text.titleSmall),
              const SizedBox(height: Space.sm),
              _manualField(l),
            ]);
          },
        ),
      ),
    ]);
  }
}

// ---------------------------------------------------------------- specs
class _SpecsFields extends StatelessWidget {
  const _SpecsFields({required this.draft, required this.onChanged});
  final _Draft draft;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final maxYear = DateTime.now().year + 1;
    final cat = draft.catalog;
    final fuels = cat != null && cat.fuelTypes.isNotEmpty ? {...cat.fuelTypes, draft.fuelType}.toList() : fuelTypes;
    final gears = cat != null && cat.transmissions.isNotEmpty ? {...cat.transmissions, draft.transmission}.toList() : transmissions;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextFormField(
        initialValue: draft.year?.toString(),
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
        decoration: InputDecoration(labelText: l.vehicleYear),
        onChanged: (s) => draft.year = int.tryParse(s),
        validator: (s) {
          final y = int.tryParse(s ?? '');
          final min = cat?.yearFrom ?? 1950;
          if (y == null || y < 1950 || y > maxYear) return l.validationYear(1950, maxYear);
          if (y < min - 5) return l.validationYear(min - 5, maxYear);
          return null;
        },
      ),
      const SizedBox(height: Space.md),
      if (cat != null && cat.engines.isNotEmpty) ...[
        Text(l.vehicleEngine, style: context.text.labelLarge),
        const SizedBox(height: Space.xs),
        Wrap(spacing: Space.xs, runSpacing: Space.xs, children: [
          for (final e in cat.engines)
            ChoiceChip(label: Text(e), selected: draft.engine == e, onSelected: (_) {
              draft.engine = e;
              onChanged();
            }),
        ]),
        const SizedBox(height: Space.md),
      ] else ...[
        TextFormField(initialValue: draft.engine, decoration: InputDecoration(labelText: '${l.vehicleEngine} (${l.commonOptional})'), onChanged: (s) => draft.engine = s.trim().isEmpty ? null : s.trim()),
        const SizedBox(height: Space.md),
      ],
      Text(l.vehicleFuel, style: context.text.labelLarge),
      const SizedBox(height: Space.xs),
      Wrap(spacing: Space.xs, runSpacing: Space.xs, children: [
        for (final f in fuels)
          ChoiceChip(label: Text(fuelLabel(l, f)), selected: draft.fuelType == f, onSelected: (_) {
            draft.fuelType = f;
            onChanged();
          }),
      ]),
      const SizedBox(height: Space.md),
      Text(l.vehicleTransmission, style: context.text.labelLarge),
      const SizedBox(height: Space.xs),
      Wrap(spacing: Space.xs, runSpacing: Space.xs, children: [
        for (final t in gears)
          ChoiceChip(label: Text(transmissionLabel(l, t)), selected: draft.transmission == t, onSelected: (_) {
            draft.transmission = t;
            onChanged();
          }),
      ]),
      const SizedBox(height: Space.md),
      Row(children: [
        Expanded(child: TextFormField(initialValue: draft.trim, decoration: InputDecoration(labelText: '${l.vehicleTrim} (${l.commonOptional})'), onChanged: (s) => draft.trim = s.trim().isEmpty ? null : s.trim())),
        const SizedBox(width: Space.sm),
        Expanded(child: TextFormField(initialValue: draft.color, decoration: InputDecoration(labelText: '${l.vehicleColor} (${l.commonOptional})'), onChanged: (s) {
          draft.color = s.trim().isEmpty ? null : s.trim();
          onChanged();
        })),
      ]),
    ]);
  }
}

class _ManualMakeModel extends StatelessWidget {
  const _ManualMakeModel({required this.draft});
  final _Draft draft;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final v = Validators(l);
    return Row(children: [
      Expanded(child: TextFormField(initialValue: draft.make, validator: v.required, decoration: InputDecoration(labelText: l.wizardMakeLabel), onChanged: (s) => draft.make = s)),
      const SizedBox(width: Space.sm),
      Expanded(child: TextFormField(initialValue: draft.model, validator: v.required, decoration: InputDecoration(labelText: l.wizardModelLabel), onChanged: (s) => draft.model = s)),
    ]);
  }
}

class _PrivateFields extends StatelessWidget {
  const _PrivateFields({required this.draft});
  final _Draft draft;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(Icons.lock_outline_rounded, size: 14, color: c.textTertiary),
        const SizedBox(width: 4),
        Expanded(child: Text(l.wizardPrivacyNote, style: context.text.bodySmall?.copyWith(color: c.textTertiary))),
      ]),
      const SizedBox(height: Space.sm),
      TextFormField(
        initialValue: draft.plate,
        textCapitalization: TextCapitalization.characters,
        inputFormatters: [LengthLimitingTextInputFormatter(16)],
        decoration: InputDecoration(labelText: '${l.vehiclePlate} (${l.commonOptional})'),
        onChanged: (s) => draft.plate = s.trim().isEmpty ? null : s.trim(),
      ),
      const SizedBox(height: Space.md),
      TextFormField(
        initialValue: draft.notes,
        maxLines: 3,
        maxLength: 500,
        decoration: InputDecoration(labelText: '${l.vehicleNotes} (${l.commonOptional})'),
        onChanged: (s) => draft.notes = s.trim().isEmpty ? null : s.trim(),
      ),
    ]);
  }
}

// ---------------------------------------------------------------- summary
class _SummaryStep extends StatelessWidget {
  const _SummaryStep({required this.draft, required this.onChanged});
  final _Draft draft;
  final VoidCallback onChanged;

  Future<void> _pick(BuildContext context) async {
    final l = context.l10n;
    final source = await showAppSheet<ImageSource>(context, builder: (ctx) => Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(leading: const Icon(Icons.photo_camera_outlined), title: Text(l.pickPhotoCamera), onTap: () => Navigator.pop(ctx, ImageSource.camera)),
          ListTile(leading: const Icon(Icons.photo_library_outlined), title: Text(l.pickPhotoGallery), onTap: () => Navigator.pop(ctx, ImageSource.gallery)),
          if (draft.photoPath != null) ListTile(leading: const Icon(Icons.delete_outline_rounded), title: Text(l.pickPhotoRemove), onTap: () => Navigator.pop(ctx)),
          const SizedBox(height: Space.md),
        ]));
    if (source == null) {
      draft.photoPath = null;
      onChanged();
      return;
    }
    final f = await ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 82);
    if (f != null) {
      draft.photoPath = f.path;
      onChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final lang = context.lang;
    return ListView(padding: const EdgeInsets.all(Space.gutter), children: [
      Text(l.wizardSummaryTitle, style: context.text.headlineMedium),
      const SizedBox(height: Space.lg),
      Pressable(
        onTap: () => _pick(context),
        child: Container(
          height: 180,
          decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(Radii.md)),
          clipBehavior: Clip.antiAlias,
          child: Stack(fit: StackFit.expand, children: [
            if (draft.photoPath != null)
              Image.file(File(draft.photoPath!), fit: BoxFit.cover, cacheWidth: 900)
            else
              Padding(padding: const EdgeInsets.all(Space.lg), child: CarIllustration(tint: vehicleTint(draft.color), bodyStyle: draft.bodyType)),
            Positioned(
              right: Space.sm,
              bottom: Space.sm,
              child: Pill(draft.photoPath == null ? l.vehiclePhotoAdd : l.vehiclePhotoChange, fg: c.textPrimary, bg: c.surfaceRaised, icon: Icons.photo_camera_outlined),
            ),
          ]),
        ),
      ),
      const SizedBox(height: Space.lg),
      Panel(
        child: Column(children: [
          MetricTile(label: l.wizardStepMake, value: draft.make),
          const Divider(height: Space.lg),
          MetricTile(label: l.wizardStepModel, value: draft.model),
          const Divider(height: Space.lg),
          MetricTile(label: l.vehicleYear, value: '${draft.year ?? '—'}'),
          if (draft.engine != null) ...[const Divider(height: Space.lg), MetricTile(label: l.vehicleEngine, value: draft.engine!)],
          const Divider(height: Space.lg),
          MetricTile(label: l.vehicleFuel, value: fuelLabel(l, draft.fuelType)),
          const Divider(height: Space.lg),
          MetricTile(label: l.vehicleTransmission, value: transmissionLabel(l, draft.transmission)),
          const Divider(height: Space.lg),
          MetricTile(label: l.vehicleMileage, value: l.commonKm(formatKm(draft.mileage ?? 0, lang))),
        ]),
      ),
      const SizedBox(height: Space.lg),
      _PrivateFields(draft: draft),
    ]);
  }
}

