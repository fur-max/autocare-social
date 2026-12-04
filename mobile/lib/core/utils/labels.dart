import 'package:material_ui/material_ui.dart';

import '../../features/maintenance/data/maintenance_models.dart';
import '../localization/l10n.dart';
import '../theme/app_colors.dart';

String fuelLabel(AppLocalizations l, String v) => switch (v) {
      'gasoline' => l.fuelGasoline,
      'diesel' => l.fuelDiesel,
      'lpg' => l.fuelLpg,
      'hybrid' => l.fuelHybrid,
      'electric' => l.fuelElectric,
      _ => l.fuelOther,
    };

String transmissionLabel(AppLocalizations l, String v) => switch (v) {
      'manual' => l.transManual,
      'automatic' => l.transAutomatic,
      'dct' => l.transDct,
      'cvt' => l.transCvt,
      _ => l.transOther,
    };

const fuelTypes = ['gasoline', 'diesel', 'lpg', 'hybrid', 'electric', 'other'];
const transmissions = ['manual', 'automatic', 'dct', 'cvt', 'other'];

String statusLabel(AppLocalizations l, ReminderStatus s) => switch (s) {
      ReminderStatus.ok => l.statusOk,
      ReminderStatus.upcoming => l.statusUpcoming,
      ReminderStatus.due => l.statusDue,
      ReminderStatus.overdue => l.statusOverdue,
      ReminderStatus.insufficientData => l.statusInsufficient,
    };

(Color fg, Color bg) statusColors(AppColors c, ReminderStatus s) => switch (s) {
      ReminderStatus.ok => (c.success, c.successSoft),
      ReminderStatus.upcoming => (c.warning, c.warningSoft),
      ReminderStatus.due => (c.danger, c.dangerSoft),
      ReminderStatus.overdue => (c.danger, c.dangerSoft),
      ReminderStatus.insufficientData => (c.textSecondary, c.neutralSoft),
    };

String postTypeLabel(AppLocalizations l, String t) => switch (t) {
      'issue' => l.postTypeIssue,
      'solution' => l.postTypeSolution,
      'maintenance' => l.postTypeMaintenance,
      _ => l.postTypeQuestion,
    };

const postTypes = ['issue', 'solution', 'maintenance', 'question'];

/// One consistent icon family (Material rounded) for every maintenance category.
IconData categoryIcon(String key) => switch (key) {
      'engine_oil' => Icons.oil_barrel_rounded,
      'oil_filter' => Icons.filter_alt_rounded,
      'air_filter' => Icons.air_rounded,
      'cabin_filter' => Icons.filter_vintage_rounded,
      'fuel_filter' => Icons.local_gas_station_rounded,
      'brake_pads' || 'brake_discs' => Icons.album_rounded,
      'brake_fluid' => Icons.water_drop_rounded,
      'tires' => Icons.trip_origin_rounded,
      'alignment' => Icons.straighten_rounded,
      'battery' => Icons.battery_charging_full_rounded,
      'timing_belt' => Icons.settings_input_component_rounded,
      'spark_plugs' => Icons.bolt_rounded,
      'transmission' => Icons.settings_rounded,
      'coolant' => Icons.thermostat_rounded,
      'ac_service' => Icons.ac_unit_rounded,
      'periodic' => Icons.build_rounded,
      'inspection' => Icons.verified_rounded,
      _ => Icons.handyman_rounded,
    };

IconData symptomCategoryIcon(String id) => switch (id) {
      'brakes' => Icons.album_rounded,
      'engine' => Icons.precision_manufacturing_rounded,
      'electrical' => Icons.bolt_rounded,
      'climate' => Icons.ac_unit_rounded,
      'steering_suspension' => Icons.directions_car_filled_rounded,
      'transmission' => Icons.settings_rounded,
      'fuel' => Icons.local_gas_station_rounded,
      'tires' => Icons.trip_origin_rounded,
      'exhaust' => Icons.cloud_rounded,
      _ => Icons.help_outline_rounded,
    };

/// Maps a free-text colour name to a paint colour for the illustration.
Color vehicleTint(String? name) {
  final n = (name ?? '').toLowerCase();
  if (n.contains('kırmızı') || n.contains('red')) return const Color(0xFFB91C1C);
  if (n.contains('mavi') || n.contains('blue')) return const Color(0xFF1D4ED8);
  if (n.contains('beyaz') || n.contains('white')) return const Color(0xFFE5E7EB);
  if (n.contains('siyah') || n.contains('black')) return const Color(0xFF1F2937);
  if (n.contains('gümüş') || n.contains('silver')) return const Color(0xFF9CA3AF);
  if (n.contains('gri') || n.contains('grey') || n.contains('gray')) return const Color(0xFF6B7280);
  if (n.contains('yeşil') || n.contains('green')) return const Color(0xFF15803D);
  if (n.contains('sarı') || n.contains('yellow')) return const Color(0xFFCA8A04);
  if (n.contains('turuncu') || n.contains('orange')) return const Color(0xFFEA580C);
  return const Color(0xFF64748B);
}
