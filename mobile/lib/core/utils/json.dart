typedef Json = Map<String, dynamic>;

Json asJson(Object? v) => v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};
List<Json> asJsonList(Object? v) => v is List ? v.whereType<Map<dynamic, dynamic>>().map((e) => Map<String, dynamic>.from(e)).toList() : <Json>[];
List<String> asStringList(Object? v) => v is List ? v.map((e) => '$e').toList() : const <String>[];
int? asInt(Object? v) => v is num ? v.toInt() : (v is String ? int.tryParse(v) : null);
double? asDouble(Object? v) => v is num ? v.toDouble() : (v is String ? double.tryParse(v) : null);
DateTime? asDate(Object? v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;
String? asStr(Object? v) => v?.toString();

class LocalizedText {
  const LocalizedText(this.tr, this.en);
  final String tr;
  final String en;
  factory LocalizedText.fromJson(Object? v) {
    final j = asJson(v);
    return LocalizedText('${j['tr'] ?? ''}', '${j['en'] ?? j['tr'] ?? ''}');
  }
  String of(String languageCode) => languageCode == 'en' ? en : tr;
}

/// Paged list returned by cursor-paginated endpoints.
class Paged<T> {
  const Paged(this.items, this.nextCursor, {this.fromCache = false});
  final List<T> items;
  final String? nextCursor;
  final bool fromCache;
  bool get hasMore => nextCursor != null;
}
