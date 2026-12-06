abstract final class JsonReader {
  static String string(Object? value) {
    if (value == null) {
      return '';
    }

    return value.toString().trim();
  }

  static String? nullableString(Object? value) {
    final text = string(value);

    return text.isEmpty ? null : text;
  }

  static DateTime? isoDate(Object? value, {bool assumeUtc = false}) {
    final text = string(value);

    if (text.isEmpty) {
      return null;
    }

    final hasZone = RegExp(r'(Z|[+-]\d{2}:?\d{2})$').hasMatch(text);

    return DateTime.tryParse(assumeUtc && !hasZone ? '${text}Z' : text);
  }

  static DateTime? epochSeconds(Object? value) {
    final seconds = num.tryParse(string(value));

    if (seconds == null || seconds <= 0) {
      return null;
    }

    return DateTime.fromMillisecondsSinceEpoch(
      (seconds * 1000).round(),
      isUtc: true,
    );
  }

  static DateTime? epochMilliseconds(Object? value) {
    final millis = num.tryParse(string(value));

    if (millis == null || millis <= 0) {
      return null;
    }

    return DateTime.fromMillisecondsSinceEpoch(millis.round(), isUtc: true);
  }

  static List<String> stringList(Object? value) {
    if (value is List) {
      return value.map(string).where((element) => element.isNotEmpty).toList();
    }

    if (value is String && value.isNotEmpty) {
      return value
          .split(',')
          .map((e) => e.trim())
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

    if (low > 0 && high > 0 && low != high) {
      return '$prefix${low.round()}–${high.round()}';
    }

    return '$prefix${(low > 0 ? low : high).round()}';
  }
}
