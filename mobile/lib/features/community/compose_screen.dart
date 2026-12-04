import 'dart:async';

import 'dart:io';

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
import '../authentication/auth_controller.dart';
import '../dashboard/data/dashboard_repository.dart';
import '../garage/data/garage_repository.dart';
import '../garage/data/vehicle.dart';
import '../issue_matching/similar_widgets.dart';
import 'data/community_models.dart';
import 'data/community_repository.dart';

class ComposeScreen extends ConsumerStatefulWidget {
  const ComposeScreen({super.key, this.vehicleId});
  final String? vehicleId;
  @override
  ConsumerState<ComposeScreen> createState() => _ComposeScreenState();
}

class _ComposeScreenState extends ConsumerState<ComposeScreen> {
  int _step = 0;
  String? _vehicleId;
  String _type = 'issue';
  String? _category;
  final Set<String> _tags = {};
  final Set<String> _conditions = {};
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _mileage = TextEditingController();
  final _service = TextEditingController();
  final _outcome = TextEditingController();
  final List<String> _localPhotos = [];
  final _problemForm = GlobalKey<FormState>();
  final _detailsForm = GlobalKey<FormState>();
  bool _publishing = false;
  bool _checkingSimilar = false;
  String? _categoryError;

  @override
  void initState() {
    super.initState();
    _vehicleId = widget.vehicleId;
  }

  @override
  void dispose() {
    for (final c in [_title, _body, _mileage, _service, _outcome]) {
      c.dispose();
    }
    super.dispose();
  }

  Json _draft() => {
        'vehicleId': _vehicleId,
        'title': _title.text.trim(),
        'body': _body.text.trim(),
        'tags': _tags.toList(),
        'conditions': _conditions.toList(),
        if (parseIntLoose(_mileage.text) != null) 'mileage': parseIntLoose(_mileage.text),
      };

  Future<void> _previewSimilar() async {
    setState(() => _checkingSimilar = true);
    try {
      final res = await ref.read(communityRepositoryProvider).similarPreview({..._draft(), 'k': 5});
      if (!mounted) return;
      final l = context.l10n;
      await showAppSheet<void>(context, builder: (ctx) => Padding(
            padding: const EdgeInsets.only(bottom: Space.lg),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SheetHeader(title: l.composeSimilarTitle, subtitle: res.results.isEmpty ? l.composeSimilarNone : l.composeSimilarBody),
              for (final r in res.results)
                Padding(
                  padding: const EdgeInsets.fromLTRB(Space.gutter, 0, Space.gutter, Space.sm),
                  child: SimilarResultCard(result: r, onTap: () {
                    Navigator.pop(ctx);
                    context.push('/community/posts/${r.post.id}');
                  }),
                ),
              const Padding(padding: EdgeInsets.symmetric(horizontal: Space.gutter), child: SimilarDisclaimer()),
            ]),
          ));
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _checkingSimilar = false);
    }
  }

  Future<void> _addPhoto() async {
    if (_localPhotos.length >= 4) return showError(context, context.l10n.composeMaxPhotos);
    final f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 80);
    if (f != null) setState(() => _localPhotos.add(f.path));
  }

  Future<void> _publish() async {
    if (!(_detailsForm.currentState?.validate() ?? true)) return;
    setState(() => _publishing = true);
    final repo = ref.read(communityRepositoryProvider);
    final l = context.l10n;
    try {
      final urls = <String>[];
      for (final path in _localPhotos) {
        urls.add(await repo.uploadPhoto(path));
      }
      final post = await repo.create({
        ..._draft(),
        'type': _type,
        'symptomCategory': _category,
        'serviceAction': _service.text.trim().isEmpty ? null : _service.text.trim(),
        'outcome': _outcome.text.trim().isEmpty ? null : _outcome.text.trim(),
        'photos': urls,
      });
      ref.invalidate(dashboardProvider);
      await ref.read(authControllerProvider.notifier).refreshProfile();
      if (!mounted) return;
      showSuccess(context, l.composePublished);
      if (post.maskedPersonalData.isNotEmpty) showError(context, l.postPersonalMasked);
      context.pop();
      unawaited(context.push('/community/posts/${post.id}'));
    } on AppException catch (e) {
      if (!mounted) return;
      showError(context, e);
      if (e.kind == AppErrorKind.emailNotVerified) unawaited(context.push('/verify-email'));
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  void _next() {
    FocusScope.of(context).unfocus();
    if (_step == 0 && _vehicleId == null) return;
    if (_step == 1) {
      setState(() => _categoryError = _category == null ? context.l10n.validationRequired : null);
      if (!_problemForm.currentState!.validate() || _category == null) return;
    }
    if (_step == 2) {
      unawaited(_publish());
      return;
    }
    setState(() => _step++);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final garage = ref.watch(garageProvider);
    final steps = [l.composeStepVehicle, l.composeStepProblem, l.composeStepDetails];
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step--);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(icon: Icon(_step == 0 ? Icons.close_rounded : Icons.arrow_back_rounded), onPressed: () => _step == 0 ? context.pop() : setState(() => _step--)),
          title: Text(l.composeTitle),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(28),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Space.gutter, 0, Space.gutter, Space.xs),
              child: Row(children: [
                for (var i = 0; i < steps.length; i++)
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      AnimatedContainer(duration: Motion.medium, height: 4, margin: const EdgeInsets.only(right: 4), decoration: BoxDecoration(color: i <= _step ? context.colors.brand : context.colors.border, borderRadius: BorderRadius.circular(2))),
                      const SizedBox(height: 4),
                      Text(steps[i], style: context.text.labelSmall?.copyWith(color: i <= _step ? context.colors.textPrimary : context.colors.textTertiary)),
                    ]),
                  ),
              ]),
            ),
          ),
        ),
        body: AsyncBody<GarageState>(
          value: garage,
          onRetry: () => ref.invalidate(garageProvider),
          data: (g) {
            if (g.vehicles.isEmpty) return EmptyState(icon: Icons.garage_rounded, title: l.garageEmpty, body: l.communityNoActiveVehicle, action: l.garageAdd, onAction: () => context.push('/vehicles/new'));
            _vehicleId ??= g.active?.id;
            final vehicle = g.vehicles.firstWhere((v) => v.id == _vehicleId, orElse: () => g.vehicles.first);
            if (_mileage.text.isEmpty) _mileage.text = '${vehicle.mileage}';
            return SafeArea(
              child: Column(children: [
                Expanded(
                  child: AnimatedSwitcher(
                    duration: context.reduceMotion ? Duration.zero : Motion.medium,
                    child: KeyedSubtree(
                      key: ValueKey(_step),
                      child: switch (_step) {
                        0 => _vehicleStep(g.vehicles, vehicle),
                        1 => _problemStep(),
                        _ => _detailsStep(vehicle),
                      },
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(Space.gutter, Space.xs, Space.gutter, Space.md),
                  child: Row(children: [
                    if (_step >= 1)
                      Expanded(child: AppButton(label: l.composeCheckSimilar, style: AppButtonStyle.secondary, loading: _checkingSimilar, onPressed: (_title.text.trim().isEmpty && _tags.isEmpty) ? null : _previewSimilar)),
                    if (_step >= 1) const SizedBox(width: Space.sm),
                    Expanded(child: AppButton(label: _step == 2 ? l.composePublish : l.commonContinue, loading: _publishing, onPressed: _next)),
                  ]),
                ),
              ]),
            );
          },
        ),
      ),
    );
  }

  Widget _vehicleStep(List<Vehicle> vehicles, Vehicle selected) {
    final l = context.l10n;
    final c = context.colors;
    final hideMileage = ref.watch(authControllerProvider).profile?.showMileageInPosts == false;
    return ListView(padding: const EdgeInsets.all(Space.gutter), children: [
      Text(l.composeVehicle, style: context.text.headlineSmall),
      const SizedBox(height: Space.md),
      for (final v in vehicles)
        Padding(
          padding: const EdgeInsets.only(bottom: Space.sm),
          child: Panel(
            onTap: () => setState(() {
              _vehicleId = v.id;
              _mileage.text = '${v.mileage}';
            }),
            border: v.id == selected.id,
            child: Row(children: [
              Icon(v.id == selected.id ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: v.id == selected.id ? c.brand : c.textTertiary),
              const SizedBox(width: Space.sm),
              Expanded(child: Text('${v.displayName} · ${v.year}', style: context.text.titleSmall)),
            ]),
          ),
        ),
      const SizedBox(height: Space.lg),
      Text(l.composeShared, style: context.text.titleSmall),
      const SizedBox(height: Space.sm),
      Panel(
        color: c.surfaceRaised,
        child: Column(children: [
          MetricTile(label: l.wizardStepMake, value: selected.make),
          const Divider(height: Space.lg),
          MetricTile(label: l.wizardStepModel, value: selected.model),
          const Divider(height: Space.lg),
          MetricTile(label: l.vehicleYear, value: '${selected.year}'),
          if (selected.engine != null) ...[const Divider(height: Space.lg), MetricTile(label: l.vehicleEngine, value: selected.engine!)],
          const Divider(height: Space.lg),
          MetricTile(label: l.vehicleFuel, value: fuelLabel(l, selected.fuelType)),
          const Divider(height: Space.lg),
          MetricTile(label: l.vehicleTransmission, value: transmissionLabel(l, selected.transmission)),
        ]),
      ),
      const SizedBox(height: Space.sm),
      Row(children: [
        Icon(Icons.lock_outline_rounded, size: 14, color: c.textTertiary),
        const SizedBox(width: 4),
        Expanded(child: Text(l.composeSharedHidden, style: context.text.bodySmall?.copyWith(color: c.textTertiary))),
      ]),
      if (hideMileage) ...[
        const SizedBox(height: Space.xs),
        Text(l.composeMileageHidden, style: context.text.bodySmall?.copyWith(color: c.textTertiary)),
      ],
    ]);
  }

  Widget _problemStep() {
    final l = context.l10n;
    final c = context.colors;
    final lang = context.lang;
    final v = Validators(l);
    final vocab = ref.watch(vocabularyProvider);
    return Form(
      key: _problemForm,
      child: ListView(padding: const EdgeInsets.all(Space.gutter), keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag, children: [
        Text(l.composeType, style: context.text.labelLarge),
        const SizedBox(height: Space.xs),
        Wrap(spacing: Space.xs, runSpacing: Space.xs, children: [
          for (final t in postTypes) ChoiceChip(label: Text(postTypeLabel(l, t)), selected: _type == t, onSelected: (_) => setState(() => _type = t)),
        ]),
        const SizedBox(height: Space.lg),
        TextFormField(
          controller: _title,
          maxLength: 120,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => setState(() {}),
          validator: (s) => v.minLength(s, 5),
          decoration: InputDecoration(labelText: l.composeTitleField, hintText: l.composeTitleHint),
        ),
        const SizedBox(height: Space.sm),
        TextFormField(
          controller: _body,
          minLines: 4,
          maxLines: 10,
          maxLength: 5000,
          textCapitalization: TextCapitalization.sentences,
          validator: (s) => v.minLength(s, 10),
          decoration: InputDecoration(labelText: l.composeBody, hintText: l.composeBodyHint, alignLabelWithHint: true),
        ),
        const SizedBox(height: Space.md),
        vocab.when(
          data: (Vocabulary voc) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.composeCategory, style: context.text.labelLarge),
            const SizedBox(height: Space.xs),
            Wrap(spacing: Space.xs, runSpacing: Space.xs, children: [
              for (final cat in voc.categories)
                ChoiceChip(
                  avatar: Icon(symptomCategoryIcon(cat.id), size: 16),
                  label: Text(cat.label.of(lang)),
                  selected: _category == cat.id,
                  onSelected: (_) => setState(() {
                    _category = cat.id;
                    _categoryError = null;
                  }),
                ),
            ]),
            if (_categoryError != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(_categoryError!, style: context.text.bodySmall?.copyWith(color: c.danger))),
            const SizedBox(height: Space.lg),
            Text(l.composeTags, style: context.text.labelLarge),
            const SizedBox(height: Space.xs),
            Wrap(spacing: Space.xs, runSpacing: Space.xs, children: [
              for (final t in [...voc.tags]..sort((a, b) => (a.category == _category ? 0 : 1) - (b.category == _category ? 0 : 1)))
                FilterChip(
                  label: Text(t.label.of(lang)),
                  selected: _tags.contains(t.id),
                  onSelected: (s) => setState(() => s ? (_tags.length < 8 ? _tags.add(t.id) : null) : _tags.remove(t.id)),
                ),
            ]),
            const SizedBox(height: Space.lg),
            Text(l.composeConditions, style: context.text.labelLarge),
            const SizedBox(height: Space.xs),
            Wrap(spacing: Space.xs, runSpacing: Space.xs, children: [
              for (final cnd in voc.conditions)
                FilterChip(label: Text(cnd.label.of(lang)), selected: _conditions.contains(cnd.id), onSelected: (s) => setState(() => s ? (_conditions.length < 6 ? _conditions.add(cnd.id) : null) : _conditions.remove(cnd.id))),
            ]),
          ]),
          loading: () => const Skeleton(height: 120),
          error: (e, _) => ErrorState(error: e, compact: true, onRetry: () => ref.invalidate(vocabularyProvider)),
        ),
      ]),
    );
  }

  Widget _detailsStep(Vehicle vehicle) {
    final l = context.l10n;
    final c = context.colors;
    final v = Validators(l);
    return Form(
      key: _detailsForm,
      child: ListView(padding: const EdgeInsets.all(Space.gutter), keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag, children: [
        TextFormField(
          controller: _mileage,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(7)],
          validator: (s) => v.mileage(s, optional: true),
          decoration: InputDecoration(labelText: l.composeMileage, suffixText: 'km'),
        ),
        const SizedBox(height: Space.md),
        TextFormField(controller: _service, maxLines: 3, maxLength: 1000, decoration: InputDecoration(labelText: '${l.composeServiceAction} (${l.commonOptional})', alignLabelWithHint: true)),
        const SizedBox(height: Space.sm),
        TextFormField(controller: _outcome, maxLines: 3, maxLength: 1000, decoration: InputDecoration(labelText: '${l.composeOutcome} (${l.commonOptional})', alignLabelWithHint: true)),
        const SizedBox(height: Space.md),
        Text(l.composePhotos, style: context.text.labelLarge),
        const SizedBox(height: Space.xs),
        SizedBox(
          height: 96,
          child: ListView(scrollDirection: Axis.horizontal, children: [
            for (final (i, path) in _localPhotos.indexed)
              Padding(
                padding: const EdgeInsets.only(right: Space.xs),
                child: Stack(children: [
                  ClipRRect(borderRadius: BorderRadius.circular(Radii.sm), child: Image.file(File(path), width: 96, height: 96, fit: BoxFit.cover, cacheWidth: 300)),
                  Positioned(
                    top: 2,
                    right: 2,
                    child: InkWell(
                      onTap: () => setState(() => _localPhotos.removeAt(i)),
                      child: Container(decoration: BoxDecoration(color: c.background.withValues(alpha: 0.8), shape: BoxShape.circle), padding: const EdgeInsets.all(2), child: const Icon(Icons.close_rounded, size: 16)),
                    ),
                  ),
                ]),
              ),
            if (_localPhotos.length < 4)
              InkWell(
                onTap: _addPhoto,
                borderRadius: BorderRadius.circular(Radii.sm),
                child: Container(
                  width: 96,
                  decoration: BoxDecoration(color: c.surfaceSunken, borderRadius: BorderRadius.circular(Radii.sm)),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.add_photo_alternate_outlined, color: c.textSecondary),
                    const SizedBox(height: 4),
                    Text(l.composeAddPhoto, textAlign: TextAlign.center, style: context.text.labelSmall?.copyWith(color: c.textSecondary)),
                  ]),
                ),
              ),
          ]),
        ),
        const SizedBox(height: Space.lg),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.health_and_safety_outlined, size: 16, color: c.textTertiary),
          const SizedBox(width: 6),
          Expanded(child: Text(l.communityDisclaimer, style: context.text.bodySmall?.copyWith(color: c.textTertiary))),
        ]),
      ]),
    );
  }
}
