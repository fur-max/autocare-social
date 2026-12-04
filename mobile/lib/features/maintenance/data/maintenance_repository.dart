import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/core_providers.dart';
import '../../../core/networking/api_client.dart';
import '../../../core/utils/json.dart';
import 'maintenance_models.dart';

class MaintenanceFilter {
  const MaintenanceFilter({required this.vehicleId, this.categoryId, this.from, this.to, this.minMileage, this.maxMileage});
  final String vehicleId;
  final String? categoryId;
  final DateTime? from;
  final DateTime? to;
  final int? minMileage;
  final int? maxMileage;

  bool get isActive => categoryId != null || from != null || to != null || minMileage != null || maxMileage != null;

  MaintenanceFilter copyWith({String? categoryId, DateTime? from, DateTime? to, int? minMileage, int? maxMileage, bool clear = false}) => clear
      ? MaintenanceFilter(vehicleId: vehicleId)
      : MaintenanceFilter(vehicleId: vehicleId, categoryId: categoryId ?? this.categoryId, from: from ?? this.from, to: to ?? this.to, minMileage: minMileage ?? this.minMileage, maxMileage: maxMileage ?? this.maxMileage);

  Map<String, Object?> toQuery() => {
        'vehicleId': vehicleId,
        'categoryId': categoryId,
        'from': from == null ? null : _d(from!),
        'to': to == null ? null : _d(to!),
        'minMileage': minMileage,
        'maxMileage': maxMileage,
      };

  @override
  bool operator ==(Object other) => other is MaintenanceFilter && other.toQuery().toString() == toQuery().toString();
  @override
  int get hashCode => toQuery().toString().hashCode;
}

String _d(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
String isoDay(DateTime d) => _d(d);

class MaintenanceRepository {
  MaintenanceRepository(this._api);
  final ApiClient _api;

  Future<List<MaintenanceCategory>> categories() async => asJsonList((await _api.get('/maintenance/categories')).data).map(MaintenanceCategory.fromJson).toList();
  Future<MaintenanceCategory> createCategory(String label, {int? km, int? months}) async =>
      MaintenanceCategory.fromJson(asJson((await _api.post('/maintenance/categories', {'label': label, 'suggestedIntervalKm': km, 'suggestedIntervalMonths': months})).data));

  Future<Paged<MaintenanceRecord>> records(MaintenanceFilter f, {String? cursor}) async {
    final r = await _api.get('/maintenance', query: {...f.toQuery(), 'limit': 30, 'cursor': cursor});
    return Paged(asJsonList(r.data).map(MaintenanceRecord.fromJson).toList(), asStr(r.meta['nextCursor']), fromCache: r.fromCache);
  }

  Future<MaintenanceRecord> record(String id) async => MaintenanceRecord.fromJson(asJson((await _api.get('/maintenance/$id')).data));
  Future<MaintenanceRecord> create(Json body) async => MaintenanceRecord.fromJson(asJson((await _api.post('/maintenance', body)).data));
  Future<MaintenanceRecord> update(String id, Json body) async => MaintenanceRecord.fromJson(asJson((await _api.patch('/maintenance/$id', body)).data));
  Future<void> delete(String id) => _api.delete('/maintenance/$id');
  Future<String> uploadDocument(String path) async => '${asJson((await _api.upload('/maintenance/documents', path)).data)['url']}';

  Future<ReminderSummary?> reminders(String vehicleId) async {
    final r = await _api.get('/reminders', query: {'vehicleId': vehicleId});
    return r.data == null ? null : ReminderSummary.fromJson(asJson(r.data));
  }

  Future<List<MaintenancePlan>> plans(String vehicleId) async => asJsonList((await _api.get('/vehicles/$vehicleId/plans')).data).map(MaintenancePlan.fromJson).toList();
  Future<void> savePlan(String vehicleId, String categoryId, {int? km, int? months, bool enabled = true}) =>
      _api.put('/vehicles/$vehicleId/plans/$categoryId', {'intervalKm': km, 'intervalMonths': months, 'enabled': enabled});
  Future<void> deletePlan(String vehicleId, String categoryId) => _api.delete('/vehicles/$vehicleId/plans/$categoryId');

  Future<CostStats> stats(String vehicleId) async => CostStats.fromJson(asJson((await _api.get('/maintenance/stats', query: {'vehicleId': vehicleId, 'months': 12})).data));
}

final maintenanceRepositoryProvider = Provider((ref) => MaintenanceRepository(ref.watch(apiClientProvider)));
final categoriesProvider = FutureProvider<List<MaintenanceCategory>>((ref) => ref.watch(maintenanceRepositoryProvider).categories());
final remindersProvider = FutureProvider.autoDispose.family<ReminderSummary?, String>((ref, vehicleId) => ref.watch(maintenanceRepositoryProvider).reminders(vehicleId));
final plansProvider = FutureProvider.autoDispose.family<List<MaintenancePlan>, String>((ref, vehicleId) => ref.watch(maintenanceRepositoryProvider).plans(vehicleId));
final recordProvider = FutureProvider.autoDispose.family<MaintenanceRecord, String>((ref, id) => ref.watch(maintenanceRepositoryProvider).record(id));
final costStatsProvider = FutureProvider.autoDispose.family<CostStats, String>((ref, vehicleId) => ref.watch(maintenanceRepositoryProvider).stats(vehicleId));
