abstract final class FirestoreValue {
  static Map<String, dynamic> encode(Object? fieldValue) {
    return switch (fieldValue) {
      null => {'nullValue': null},
      final bool isTrue => {'booleanValue': isTrue},
      final int integer => {'integerValue': '$integer'},
      final double number => {'doubleValue': number},
      final DateTime time => {'timestampValue': time.toUtc().toIso8601String()},
      final String text => {'stringValue': text},
      final List<Object?> elements => {
        'arrayValue': {'values': elements.map(encode).toList()},
      },
      final Map<String, Object?> fields => {
        'mapValue': {'fields': encodeFields(fields)},
      },
      _ => throw ArgumentError.value(
        fieldValue,
        'fieldValue',
        'Not a Firestore value',
      ),
    };
  }

  static Map<String, dynamic> encodeFields(Map<String, Object?> fields) {
    return {
      for (final field in fields.entries) field.key: encode(field.value),
    };
  }

  static Object? decode(Map<String, dynamic> encodedValue) {
    if (encodedValue.containsKey('stringValue')) {
      return encodedValue['stringValue'] as String;
    }

    if (encodedValue.containsKey('booleanValue')) {
      return encodedValue['booleanValue'] as bool;
    }

    if (encodedValue.containsKey('integerValue')) {
      return int.parse('${encodedValue['integerValue']}');
    }

    if (encodedValue.containsKey('doubleValue')) {
      return (encodedValue['doubleValue'] as num).toDouble();
    }

    if (encodedValue.containsKey('timestampValue')) {
      return DateTime.parse(encodedValue['timestampValue'] as String).toUtc();
    }

    if (encodedValue.containsKey('arrayValue')) {
      final array = encodedValue['arrayValue'] as Map<String, dynamic>;
      final values = array['values'] as List? ?? const [];

      return values.cast<Map<String, dynamic>>().map(decode).toList();
    }

    if (encodedValue.containsKey('mapValue')) {
      final map = encodedValue['mapValue'] as Map<String, dynamic>;

      return decodeFields(map['fields'] as Map<String, dynamic>? ?? const {});
    }

    return null;
  }

  static Map<String, Object?> decodeFields(Map<String, dynamic> fields) {
    return {
      for (final field in fields.entries)
        field.key: decode(field.value as Map<String, dynamic>),
    };
  }
}
