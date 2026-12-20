abstract final class HtmlToText {
  static final _blockTags = RegExp(
    r'(?:\s*<\s*/?\s*(?:br|p|div|ul|ol|li|h[1-6]|tr)\b[^>]*>\s*)+',
    caseSensitive: false,
  );
  static final _tags = RegExp('<[^>]*>');
  static final _numericEntity = RegExp('&#(x?)([0-9a-fA-F]+);');
  static final _spaces = RegExp(r'[ \t\u00a0]+');
  static final _blankLines = RegExp(r'\n\s*\n+');

  static const _namedEntities = {
    '&amp;': '&',
    '&lt;': '<',
    '&gt;': '>',
    '&quot;': '"',
    '&apos;': "'",
    '&nbsp;': ' ',
    '&ndash;': '–',
    '&mdash;': '—',
    '&hellip;': '…',
    '&rsquo;': '’',
    '&lsquo;': '‘',
    '&rdquo;': '”',
    '&ldquo;': '“',
    '&bull;': '•',
  };

  static String decodeEntities(String input) {
    var text = input.replaceAllMapped(_numericEntity, (match) {
      final isHex = match.group(1)!.isNotEmpty;
      final code = int.tryParse(match.group(2)!, radix: isHex ? 16 : 10);

      if (code == null) {
        return match.group(0)!;
      }

      return String.fromCharCode(code);
    });

    for (final namedEntity in _namedEntities.entries) {
      text = text.replaceAll(namedEntity.key, namedEntity.value);
    }

    return text;
  }

  static String convert(String? html) {
    if (html == null || html.isEmpty) {
      return '';
    }

    final decodedMarkup = html.contains('&lt;') ? decodeEntities(html) : html;

    final withBreaks = decodedMarkup.replaceAll(_blockTags, '\n');
    final withoutTags = withBreaks.replaceAll(_tags, ' ');

    return decodeEntities(withoutTags)
        .replaceAll(_spaces, ' ')
        .replaceAll(RegExp(r' *\n *'), '\n')
        .replaceAll(_blankLines, '\n\n')
        .trim();
  }
}
