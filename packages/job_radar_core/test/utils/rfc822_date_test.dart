import 'package:job_radar_core/job_radar_core.dart';
import 'package:test/test.dart';

void main() {
  test(
    'given an RFC 822 date with offset '
    'when parsed '
    'then returns the UTC instant',
    () {
      expect(
        Rfc822Date.tryParse('Fri, 13 Nov 2026 15:58:18 -0300'),
        DateTime.utc(2026, 11, 13, 18, 58, 18),
      );
    },
  );

  test(
    'given an RFC 822 date in GMT '
    'when parsed '
    'then returns it unchanged',
    () {
      expect(
        Rfc822Date.tryParse('Thu, 03 Dec 2026 16:40:05 GMT'),
        DateTime.utc(2026, 12, 3, 16, 40, 5),
      );
    },
  );

  test(
    'given garbage '
    'when parsed '
    'then returns null',
    () {
      expect(Rfc822Date.tryParse('yesterday'), isNull);
      expect(Rfc822Date.tryParse(null), isNull);
    },
  );
}
