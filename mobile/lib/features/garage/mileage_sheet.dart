import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/feedback.dart';
import '../dashboard/data/dashboard_repository.dart';
import '../maintenance/data/maintenance_repository.dart';
import 'data/garage_repository.dart';
import 'data/vehicle.dart';

/// Opens the quick odometer update sheet. Returns true when the mileage changed.
Future<bool> showMileageSheet(BuildContext context, Vehicle vehicle) async =>
    await showAppSheet<bool>(context, builder: (_) => _MileageSheet(vehicle: vehicle)) ?? false;

class _MileageSheet extends ConsumerStatefulWidget {
  const _MileageSheet({required this.vehicle});
  final Vehicle vehicle;
  @override
  ConsumerState<_MileageSheet> createState() => _MileageSheetState();
}

class _MileageSheetState extends ConsumerState<_MileageSheet> {
  final _form = GlobalKey<FormState>();
  late final _ctrl = TextEditingController(text: '${widget.vehicle.mileage}');
  bool _correction = false;
  bool _busy = false;

  int? get _value => parseIntLoose(_ctrl.text);
  bool get _isLower => (_value ?? widget.vehicle.mileage) < widget.vehicle.mileage;

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref.read(garageRepositoryProvider).updateMileage(widget.vehicle.id, _value!, correction: _correction);
      ref
        ..invalidate(garageProvider)
        ..invalidate(dashboardProvider)
        ..invalidate(vehicleProvider(widget.vehicle.id))
        ..invalidate(remindersProvider(widget.vehicle.id))
        ..invalidate(mileageHistoryProvider(widget.vehicle.id));
      if (!mounted) return;
      showSuccess(context, context.l10n.mileageSheetUpdated);
      Navigator.pop(context, true);
    } on AppException catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return Form(
      key: _form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SheetHeader(title: l.mileageSheetTitle, subtitle: '${widget.vehicle.displayName} · ${l.mileageSheetCurrent(l.commonKm(formatKm(widget.vehicle.mileage, context.lang)))}'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.gutter),
          child: TextFormField(
            controller: _ctrl,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(7)],
            style: context.text.displaySmall?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
            textAlign: TextAlign.center,
            onChanged: (_) => setState(() {}),
            validator: (v) => Validators(l).mileage(v) ?? (_isLower && !_correction ? l.errorMileageDecrease(formatKm(widget.vehicle.mileage, context.lang)) : null),
            decoration: const InputDecoration(suffixText: 'km'),
          ),
        ),
        AnimatedSize(
          duration: Motion.medium,
          curve: Motion.emphasized,
          child: _isLower
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(Space.gutter, Space.md, Space.gutter, 0),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l.mileageSheetLowerWarn, style: context.text.bodySmall?.copyWith(color: c.warning)),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _correction,
                      onChanged: (v) => setState(() => _correction = v ?? false),
                      title: Text(l.mileageSheetCorrection, style: context.text.bodyMedium),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  ]),
                )
              : const SizedBox(width: double.infinity),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.gutter, Space.lg, Space.gutter, Space.lg),
          child: AppButton(label: l.commonSave, loading: _busy, onPressed: _save),
        ),
      ]),
    );
  }
}
