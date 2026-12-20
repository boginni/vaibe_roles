abstract final class JsonReader {
  static String string(Object? jsonField) {
    if (jsonField == null) {
      return '';
    }

    return jsonField.toString().trim();
  }

  static String? nullableString(Object? jsonField) {
    final text = string(jsonField);

    return text.isEmpty ? null : text;
  }

  static DateTime? isoDate(Object? jsonField, {bool shouldAssumeUtc = false}) {
    final text = string(jsonField);

    if (text.isEmpty) {
      return null;
    }

    final hasZone = RegExp(r'(Z|[+-]\d{2}:?\d{2})$').hasMatch(text);

    final isZonelessUtc = shouldAssumeUtc && hasZone == false;

    return DateTime.tryParse(isZonelessUtc ? '${text}Z' : text);
  }

  static DateTime? epochSeconds(Object? jsonField) {
    final seconds = num.tryParse(string(jsonField));

    if (seconds == null || seconds <= 0) {
      return null;
    }

    return DateTime.fromMillisecondsSinceEpoch(
      (seconds * 1000).round(),
      isUtc: true,
    );
  }

  static DateTime? epochMilliseconds(Object? jsonField) {
    final millis = num.tryParse(string(jsonField));

    if (millis == null || millis <= 0) {
      return null;
    }

    return DateTime.fromMillisecondsSinceEpoch(millis.round(), isUtc: true);
  }

  static List<String> stringList(Object? jsonField) {
    if (jsonField is List) {
      return jsonField
          .map(string)
          .where((element) => element.isNotEmpty)
          .toList();
    }

    if (jsonField is String && jsonField.isNotEmpty) {
      return jsonField
          .split(',')
          .map((part) => part.trim())
          .where((element) => element.isNotEmpty)
          .toList();
    }

    return const [];
  }

  static String? salaryRange(Object? min, Object? max, {String? currency}) {
    final low = num.tryParse(string(min)) ?? 0;
    final high = num.tryParse(string(max)) ?? 0;

    if (low <= 0 && high <= 0) {
      return null;
    }

    final prefix = currency == null || currency.isEmpty ? '' : '$currency ';

    final isRange = low > 0 && high > 0 && low != high;

    if (isRange) {
      return '$prefix${low.round()}–${high.round()}';
    }

    return '$prefix${(low > 0 ? low : high).round()}';
  }
}
