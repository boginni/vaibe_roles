import 'package:job_radar_core/job_radar_core.dart';
import 'package:test/test.dart';

void main() {
  test(
    'given html with block tags and entities '
    'when converted '
    'then returns readable plain text',
    () {
      const html =
          '<p>Hello &amp; welcome</p><ul><li>Flutter</li><li>Dart&#x2F;Go</li></ul>Bye&nbsp;now&#39;';

      expect(
        HtmlToText.convert(html),
        "Hello & welcome\nFlutter\nDart/Go\nBye now'",
      );
    },
  );

  test(
    'given entity-escaped markup '
    'when converted '
    'then decodes before stripping tags',
    () {
      expect(
        HtmlToText.convert('&lt;p&gt;Hi &amp;amp; bye&lt;/p&gt;'),
        'Hi & bye',
      );
    },
  );

  test(
    'given null or empty input '
    'when converted '
    'then returns an empty string',
    () {
      expect(HtmlToText.convert(null), '');
      expect(HtmlToText.convert(''), '');
    },
  );
}
