import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/core_providers.dart';
import '../../../core/networking/api_client.dart';
import '../../../core/utils/json.dart';
import 'vehicle.dart';

class GarageRepository {
  GarageRepository(this._api);
  final ApiClient _api;

  Future<(List<Vehicle>, String?)> vehicles() async {
    final r = await _api.get('/vehicles');
    return (asJsonList(r.data).map(Vehicle.fromJson).toList(), asStr(r.meta['activeVehicleId']));
  }

  Future<Vehicle> vehicle(String id) async => Vehicle.fromJson(asJson((await _api.get('/vehicles/$id')).data));
  Future<Vehicle> create(Json body) async => Vehicle.fromJson(asJson((await _api.post('/vehicles', body)).data));
  Future<Vehicle> update(String id, Json body) async => Vehicle.fromJson(asJson((await _api.patch('/vehicles/$id', body)).data));
  Future<void> delete(String id) => _api.delete('/vehicles/$id');
  Future<void> activate(String id) => _api.post('/vehicles/$id/activate');
  Future<Vehicle> updateMileage(String id, int mileage, {bool correction = false}) async =>
      Vehicle.fromJson(asJson((await _api.post('/vehicles/$id/mileage', {'mileage': mileage, 'correction': correction})).data));
  Future<Vehicle> uploadPhoto(String id, String path) async => Vehicle.fromJson(asJson((await _api.upload('/vehicles/$id/photo', path)).data));
  Future<List<MileageEntry>> mileageHistory(String id) async => asJsonList((await _api.get('/vehicles/$id/mileage', query: {'limit': 30})).data).map(MileageEntry.fromJson).toList();

  Future<List<CatalogMake>> makes() async => asJsonList((await _api.get('/catalog/makes')).data).map(CatalogMake.fromJson).toList();
  Future<List<CatalogModel>> models(String make) async => asJsonList((await _api.get('/catalog/models', query: {'make': make})).data).map(CatalogModel.fromJson).toList();
}

final garageRepositoryProvider = Provider((ref) => GarageRepository(ref.watch(apiClientProvider)));

class GarageState {
  const GarageState(this.vehicles, this.activeVehicleId);
  final List<Vehicle> vehicles;
  final String? activeVehicleId;
  Vehicle? get active => vehicles.where((v) => v.id == activeVehicleId).firstOrNull ?? vehicles.firstOrNull;
}

final garageProvider = FutureProvider.autoDispose<GarageState>((ref) async {
  final (list, active) = await ref.watch(garageRepositoryProvider).vehicles();
  return GarageState(list, active);
});

final vehicleProvider = FutureProvider.autoDispose.family<Vehicle, String>((ref, id) => ref.watch(garageRepositoryProvider).vehicle(id));
final mileageHistoryProvider = FutureProvider.autoDispose.family<List<MileageEntry>, String>((ref, id) => ref.watch(garageRepositoryProvider).mileageHistory(id));
final catalogMakesProvider = FutureProvider<List<CatalogMake>>((ref) => ref.watch(garageRepositoryProvider).makes());
final catalogModelsProvider = FutureProvider.family<List<CatalogModel>, String>((ref, make) => ref.watch(garageRepositoryProvider).models(make));
