/// The API serializes money and coordinates as *strings*
/// (`"256.17"`, `"24.71360000"`) while other numeric fields arrive as real
/// JSON numbers (`"average_rating": 0`). A plain `as num?` cast throws on the
/// string form, so every field that can come back either way is read here.
class JsonNumber {
  const JsonNumber._();

  /// Returns `null` for null, a non-numeric string, or any other type —
  /// never throws, so one odd field can't fail a whole response.
  static num? tryParse(Object? value) {
    if (value is num) return value;
    if (value is String) return num.tryParse(value.trim());
    return null;
  }

  static double? tryParseDouble(Object? value) => tryParse(value)?.toDouble();
}
