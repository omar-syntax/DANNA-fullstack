/// Small, dependency-free parsing helpers shared by the API models.
library;

///
/// Every helper is defensive: missing, null or mistyped values produce a
/// sensible fallback instead of throwing.

/// Reads a string from [value]. Numbers are accepted so that ids sent as
/// numbers never break a text field.
String jsonString(dynamic value, [String fallback = '']) {
  if (value is String) return value;
  if (value is num) return value.toString();
  return fallback;
}

/// Like [jsonString], but keeps "field absent" as `null`.
String? jsonNullableString(dynamic value) {
  if (value is String) return value;
  if (value is num) return value.toString();
  return null;
}

/// Parses an id from a `String` or a `num`. Returns `null` when unusable.
int? jsonId(dynamic value) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

/// Nullable integer version of [jsonId].
int? jsonNullableInt(dynamic value) => jsonId(value);

/// Parses an integer from a number or a numeric string.
int jsonInt(dynamic value, [int fallback = 0]) {
  if (value is num) return value.toInt();
  if (value is String) {
    final trimmed = value.trim();
    final asInt = int.tryParse(trimmed);
    if (asInt != null) return asInt;
    final asDouble = double.tryParse(trimmed);
    if (asDouble != null) return asDouble.toInt();
  }
  return fallback;
}

/// Parses a decimal value. API prices arrive as decimal strings.
double? jsonNullableDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim());
  return null;
}

/// Non-nullable counterpart of [jsonNullableDouble].
double jsonDouble(dynamic value, [double fallback = 0.0]) =>
    jsonNullableDouble(value) ?? fallback;

/// Parses booleans sent as `bool`, `num` or common string spellings.
bool jsonBool(dynamic value, [bool fallback = false]) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    switch (value.trim().toLowerCase()) {
      case 'true':
      case '1':
      case 'yes':
        return true;
      case 'false':
      case '0':
      case 'no':
        return false;
    }
  }
  return fallback;
}

/// Parses an ISO-8601 (or date-only) string via [DateTime.tryParse].
DateTime? jsonDate(dynamic value) {
  if (value is String) return DateTime.tryParse(value.trim());
  return null;
}

/// Coerces any map-like value into a string-keyed map.
Map<String, dynamic> jsonMap(dynamic value) {
  if (value is! Map) return const <String, dynamic>{};
  final result = <String, dynamic>{};
  value.forEach((dynamic key, dynamic item) {
    result[key.toString()] = item;
  });
  return result;
}

/// Coerces any list-like value into a list of string-keyed maps,
/// skipping entries that are not maps.
List<Map<String, dynamic>> jsonMapList(dynamic value) {
  if (value is! List) return const <Map<String, dynamic>>[];
  final result = <Map<String, dynamic>>[];
  for (final item in value) {
    if (item is Map) result.add(jsonMap(item));
  }
  return List<Map<String, dynamic>>.unmodifiable(result);
}

/// Reads a list of scalar strings, skipping unusable entries.
List<String> jsonStringList(dynamic value) {
  if (value is! List) return const <String>[];
  final result = <String>[];
  for (final item in value) {
    final text = jsonNullableString(item);
    if (text != null) result.add(text);
  }
  return List<String>.unmodifiable(result);
}

/// Formats a date as `yyyy-MM-dd` without pulling in `intl`.
String? formatDateOnly(DateTime? date) {
  if (date == null) return null;
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}
