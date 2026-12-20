abstract final class Rfc822Date {
  static const _months = {
    'jan': 1,
    'feb': 2,
    'mar': 3,
    'apr': 4,
    'may': 5,
    'jun': 6,
    'jul': 7,
    'aug': 8,
    'sep': 9,
    'oct': 10,
    'nov': 11,
    'dec': 12,
  };

  static final _pattern = RegExp(
    r'(\d{1,2})\s+([A-Za-z]{3})\s+(\d{4})\s+(\d{2}):(\d{2})(?::(\d{2}))?\s*([+-]\d{4}|GMT|UTC|Z)?',
  );

  static DateTime? tryParse(String? input) {
    if (input == null) {
      return null;
    }

    final match = _pattern.firstMatch(input);
    final month = _months[match?.group(2)?.toLowerCase()];

    if (match == null || month == null) {
      return null;
    }

    final utc = DateTime.utc(
      int.parse(match.group(3)!),
      month,
      int.parse(match.group(1)!),
      int.parse(match.group(4)!),
      int.parse(match.group(5)!),
      int.parse(match.group(6) ?? '0'),
    );

    final zone = match.group(7);

    final isNumericZone = zone != null && RegExp(r'^[+-]\d{4}$').hasMatch(zone);

    if (zone == null || isNumericZone == false) {
      return utc;
    }

    final sign = zone.startsWith('-') ? -1 : 1;
    final offset = Duration(
      hours: int.parse(zone.substring(1, 3)),
      minutes: int.parse(zone.substring(3, 5)),
    );

    return utc.subtract(offset * sign);
  }
}
