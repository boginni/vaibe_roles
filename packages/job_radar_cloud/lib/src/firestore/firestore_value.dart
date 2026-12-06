abstract final class FirestoreValue {
  static Map<String, dynamic> encode(Object? value) {
    return switch (value) {
      null => {'nullValue': null},
      final bool v => {'booleanValue': v},
      final int v => {'integerValue': '$v'},
      final double v => {'doubleValue': v},
      final DateTime v => {'timestampValue': v.toUtc().toIso8601String()},
      final String v => {'stringValue': v},
      final List<Object?> v => {
        'arrayValue': {'values': v.map(encode).toList()},
      },
      final Map<String, Object?> v => {
        'mapValue': {'fields': encodeFields(v)},
      },
      _ => throw ArgumentError.value(value, 'value', 'Not a Firestore value'),
    };
  }

  static Map<String, dynamic> encodeFields(Map<String, Object?> fields) {
    return {
      for (final entry in fields.entries) entry.key: encode(entry.value),
    };
  }

  static Object? decode(Map<String, dynamic> value) {
    if (value.containsKey('stringValue')) {
      return value['stringValue'] as String;
    }

    if (value.containsKey('booleanValue')) {
      return value['booleanValue'] as bool;
    }

    if (value.containsKey('integerValue')) {
      return int.parse('${value['integerValue']}');
    }

    if (value.containsKey('doubleValue')) {
      return (value['doubleValue'] as num).toDouble();
    }

    if (value.containsKey('timestampValue')) {
      return DateTime.parse(value['timestampValue'] as String).toUtc();
    }

    if (value.containsKey('arrayValue')) {
      final array = value['arrayValue'] as Map<String, dynamic>;
      final values = array['values'] as List? ?? const [];

      return values.cast<Map<String, dynamic>>().map(decode).toList();
    }

    if (value.containsKey('mapValue')) {
      final map = value['mapValue'] as Map<String, dynamic>;

      return decodeFields(map['fields'] as Map<String, dynamic>? ?? const {});
    }

    return null;
  }

  static Map<String, Object?> decodeFields(Map<String, dynamic> fields) {
    return {
      for (final entry in fields.entries)
        entry.key: decode(entry.value as Map<String, dynamic>),
    };
  }
}
