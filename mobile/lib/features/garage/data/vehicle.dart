import '../../../core/utils/json.dart';

class Vehicle {
  const Vehicle({
    required this.id,
    required this.make,
    required this.model,
    required this.year,
    required this.trim,
    required this.engine,
    required this.fuelType,
    required this.transmission,
    required this.color,
    required this.mileage,
    required this.mileageUpdatedAt,
    required this.photoUrl,
    required this.plate,
    required this.notes,
    required this.catalogModelId,
  });

  final String id;
  final String make;
  final String model;
  final int year;
  final String? trim;
  final String? engine;
  final String fuelType;
  final String transmission;
  final String? color;
  final int mileage;
  final DateTime mileageUpdatedAt;
  final String? photoUrl;
  final String? plate;
  final String? notes;
  final String? catalogModelId;

  String get displayName => '$make $model';
  int get daysSinceMileageUpdate => DateTime.now().difference(mileageUpdatedAt).inDays;

  factory Vehicle.fromJson(Json j) => Vehicle(
        id: '${j['id']}',
        make: '${j['make']}',
        model: '${j['model']}',
        year: asInt(j['year']) ?? 0,
        trim: asStr(j['trim']),
        engine: asStr(j['engine']),
        fuelType: '${j['fuelType'] ?? 'other'}',
        transmission: '${j['transmission'] ?? 'other'}',
        color: asStr(j['color']),
        mileage: asInt(j['mileage']) ?? 0,
        mileageUpdatedAt: asDate(j['mileageUpdatedAt']) ?? DateTime.now(),
        photoUrl: asStr(j['photoUrl']),
        plate: asStr(j['plate']),
        notes: asStr(j['notes']),
        catalogModelId: asStr(j['catalogModelId']),
      );
}

class CatalogMake {
  const CatalogMake(this.make, this.modelCount);
  final String make;
  final int modelCount;
  factory CatalogMake.fromJson(Json j) => CatalogMake('${j['make']}', asInt(j['modelCount']) ?? 0);
}

class CatalogModel {
  const CatalogModel({required this.id, required this.make, required this.model, required this.yearFrom, required this.yearTo, required this.engines, required this.fuelTypes, required this.transmissions, required this.bodyType});
  final String id;
  final String make;
  final String model;
  final int yearFrom;
  final int? yearTo;
  final List<String> engines;
  final List<String> fuelTypes;
  final List<String> transmissions;
  final String bodyType;
  factory CatalogModel.fromJson(Json j) => CatalogModel(
        id: '${j['id']}',
        make: '${j['make']}',
        model: '${j['model']}',
        yearFrom: asInt(j['yearFrom']) ?? 1990,
        yearTo: asInt(j['yearTo']),
        engines: asStringList(j['engines']),
        fuelTypes: asStringList(j['fuelTypes']),
        transmissions: asStringList(j['transmissions']),
        bodyType: '${j['bodyType'] ?? ''}',
      );
}

class MileageEntry {
  const MileageEntry(this.id, this.mileage, this.recordedAt, this.source);
  final String id;
  final int mileage;
  final DateTime recordedAt;
  final String source;
  factory MileageEntry.fromJson(Json j) => MileageEntry('${j['id']}', asInt(j['mileage']) ?? 0, asDate(j['recordedAt']) ?? DateTime.now(), '${j['source']}');
}
