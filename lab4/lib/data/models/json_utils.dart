/// Functii ajutatoare pentru deserializarea defensiva a JSON-ului.
library;

typedef Json = Map<String, dynamic>;

String requireString(Json json, String key) {
  final value = json[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('Missing or invalid field "$key"');
}

String readString(Json json, String key, [String fallback = '']) {
  final value = json[key];
  return value is String ? value : fallback;
}

String? readNullableString(Json json, String key) {
  final value = json[key];
  return value is String ? value : null;
}

double readDouble(Json json, String key, [double fallback = 0]) {
  final value = json[key];
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? fallback;
  return fallback;
}

double? readNullableDouble(Json json, String key) {
  final value = json[key];
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

int readInt(Json json, String key, [int fallback = 0]) {
  final value = json[key];
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

bool readBool(Json json, String key, [bool fallback = false]) {
  final value = json[key];
  return value is bool ? value : fallback;
}

Json? readObject(Json json, String key) {
  final value = json[key];
  return value is Map<String, dynamic> ? value : null;
}

List<T> readList<T>(Json json, String key, T Function(Json item) parse) {
  final value = json[key];
  if (value is! List) return <T>[];
  return value.whereType<Map<String, dynamic>>().map(parse).toList();
}

List<String> readStringList(Json json, String key) {
  final value = json[key];
  if (value is! List) return const [];
  return value.whereType<String>().toList();
}
