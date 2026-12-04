import '../../../core/utils/json.dart';

class MaintenanceCategory {
  const MaintenanceCategory({required this.id, required this.key, required this.label, required this.icon, required this.system, required this.suggestedIntervalKm, required this.suggestedIntervalMonths});
  final String id;
  final String key;
  final LocalizedText label;
  final String icon;
  final bool system;
  final int? suggestedIntervalKm;
  final int? suggestedIntervalMonths;
  factory MaintenanceCategory.fromJson(Json j) => MaintenanceCategory(
        id: '${j['id']}',
        key: '${j['key']}',
        label: LocalizedText.fromJson(j['label']),
        icon: '${j['icon'] ?? 'wrench'}',
        system: j['system'] == true,
        suggestedIntervalKm: asInt(j['suggestedIntervalKm']),
        suggestedIntervalMonths: asInt(j['suggestedIntervalMonths']),
      );
}

class MaintenanceRecord {
  const MaintenanceRecord({
    required this.id,
    required this.vehicleId,
    required this.categoryId,
    required this.date,
    required this.mileage,
    required this.serviceName,
    required this.cost,
    required this.currency,
    required this.notes,
    required this.documentUrl,
    required this.nextDueDate,
    required this.nextDueMileage,
    required this.source,
    required this.createdAt,
    required this.updatedAt,
    this.warnings = const [],
  });
  final String id;
  final String vehicleId;
  final String categoryId;
  final DateTime date;
  final int mileage;
  final String? serviceName;
  final double? cost;
  final String currency;
  final String? notes;
  final String? documentUrl;
  final DateTime? nextDueDate;
  final int? nextDueMileage;
  final String source;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<String> warnings;

  factory MaintenanceRecord.fromJson(Json j) => MaintenanceRecord(
        id: '${j['id']}',
        vehicleId: '${j['vehicleId']}',
        categoryId: '${j['categoryId']}',
        date: asDate(j['date']) ?? DateTime.now(),
        mileage: asInt(j['mileage']) ?? 0,
        serviceName: asStr(j['serviceName']),
        cost: asDouble(j['cost']),
        currency: '${j['currency'] ?? 'TRY'}',
        notes: asStr(j['notes']),
        documentUrl: asStr(j['documentUrl']),
        nextDueDate: asDate(j['nextDueDate']),
        nextDueMileage: asInt(j['nextDueMileage']),
        source: '${j['source'] ?? 'manual'}',
        createdAt: asDate(j['createdAt']),
        updatedAt: asDate(j['updatedAt']),
        warnings: asStringList(j['warnings']),
      );
}

enum ReminderStatus { ok, upcoming, due, overdue, insufficientData }

ReminderStatus parseStatus(Object? s) => switch (s) {
      'ok' => ReminderStatus.ok,
      'upcoming' => ReminderStatus.upcoming,
      'due' => ReminderStatus.due,
      'overdue' => ReminderStatus.overdue,
      _ => ReminderStatus.insufficientData,
    };

class ReminderResult {
  const ReminderResult({required this.status, required this.triggeredBy, required this.nextDueMileage, required this.remainingKm, required this.nextDueDate, required this.remainingDays, required this.progress, required this.mileageStale, required this.warnings});
  final ReminderStatus status;
  final List<String> triggeredBy;
  final int? nextDueMileage;
  final int? remainingKm;
  final DateTime? nextDueDate;
  final int? remainingDays;
  final double? progress;
  final bool mileageStale;
  final List<String> warnings;
  factory ReminderResult.fromJson(Object? v) {
    final j = asJson(v);
    return ReminderResult(
      status: parseStatus(j['status']),
      triggeredBy: asStringList(j['triggeredBy']),
      nextDueMileage: asInt(j['nextDueMileage']),
      remainingKm: asInt(j['remainingKm']),
      nextDueDate: asDate(j['nextDueDate']),
      remainingDays: asInt(j['remainingDays']),
      progress: asDouble(j['progress']),
      mileageStale: j['mileageStale'] == true,
      warnings: asStringList(j['warnings']),
    );
  }
}

class Reminder {
  const Reminder({required this.categoryId, required this.categoryKey, required this.label, required this.planId, required this.intervalKm, required this.intervalMonths, required this.lastServiceDate, required this.lastServiceMileage, required this.estimatedMileageDueDate, required this.result});
  final String categoryId;
  final String categoryKey;
  final LocalizedText label;
  final String? planId;
  final int? intervalKm;
  final int? intervalMonths;
  final DateTime? lastServiceDate;
  final int? lastServiceMileage;
  final DateTime? estimatedMileageDueDate;
  final ReminderResult result;
  factory Reminder.fromJson(Json j) {
    final cat = asJson(j['category']);
    final last = j['lastService'] == null ? null : asJson(j['lastService']);
    return Reminder(
      categoryId: '${j['categoryId']}',
      categoryKey: '${cat['key'] ?? 'custom'}',
      label: LocalizedText.fromJson(cat['label']),
      planId: asStr(j['planId']),
      intervalKm: asInt(j['intervalKm']),
      intervalMonths: asInt(j['intervalMonths']),
      lastServiceDate: last == null ? null : asDate(last['date']),
      lastServiceMileage: last == null ? null : asInt(last['mileage']),
      estimatedMileageDueDate: asDate(j['estimatedMileageDueDate']),
      result: ReminderResult.fromJson(j['result']),
    );
  }
}

class TrackingScore {
  const TrackingScore({required this.score, required this.counts, required this.considered, required this.weights});
  final int? score;
  final Map<ReminderStatus, int> counts;
  final int considered;
  final Map<String, double> weights;
  factory TrackingScore.fromJson(Object? v) {
    final j = asJson(v);
    final c = asJson(j['counts']);
    return TrackingScore(
      score: asInt(j['score']),
      counts: {for (final s in ['ok', 'upcoming', 'due', 'overdue', 'insufficient_data']) parseStatus(s): asInt(c[s]) ?? 0},
      considered: asInt(j['considered']) ?? 0,
      weights: asJson(j['weights']).map((k, v) => MapEntry(k, asDouble(v) ?? 0)),
    );
  }
}

class ReminderSummary {
  const ReminderSummary({required this.vehicleId, required this.reminders, required this.score, required this.mileageStale, required this.averageDailyKm});
  final String vehicleId;
  final List<Reminder> reminders;
  final TrackingScore score;
  final bool mileageStale;
  final double? averageDailyKm;

  Reminder? get next => reminders.where((r) => r.result.status != ReminderStatus.insufficientData).firstOrNull;
  List<Reminder> get overdue => reminders.where((r) => r.result.status == ReminderStatus.overdue).toList();
  List<Reminder> get attention => reminders.where((r) => r.result.status == ReminderStatus.overdue || r.result.status == ReminderStatus.due).toList();

  factory ReminderSummary.fromJson(Json j) => ReminderSummary(
        vehicleId: '${j['vehicleId']}',
        reminders: asJsonList(j['reminders']).map(Reminder.fromJson).toList(),
        score: TrackingScore.fromJson(j['score']),
        mileageStale: j['mileageStale'] == true,
        averageDailyKm: asDouble(j['averageDailyKm']),
      );
}

class MaintenancePlan {
  const MaintenancePlan(this.id, this.categoryId, this.intervalKm, this.intervalMonths, this.enabled);
  final String id;
  final String categoryId;
  final int? intervalKm;
  final int? intervalMonths;
  final bool enabled;
  factory MaintenancePlan.fromJson(Json j) => MaintenancePlan('${j['id']}', '${j['categoryId']}', asInt(j['intervalKm']), asInt(j['intervalMonths']), j['enabled'] != false);
}

class CostStats {
  const CostStats({required this.total, required this.recordCount, required this.recordsWithCost, required this.byCategory, required this.byMonth});
  final double total;
  final int recordCount;
  final int recordsWithCost;
  final Map<String, double> byCategory;
  final List<(String month, double amount)> byMonth;
  factory CostStats.fromJson(Json j) => CostStats(
        total: asDouble(j['total']) ?? 0,
        recordCount: asInt(j['recordCount']) ?? 0,
        recordsWithCost: asInt(j['recordsWithCost']) ?? 0,
        byCategory: asJson(j['byCategory']).map((k, v) => MapEntry(k, asDouble(v) ?? 0)),
        byMonth: asJsonList(j['byMonth']).map((m) => ('${m['month']}', asDouble(m['amount']) ?? 0)).toList(),
      );
}
