import '../data/models/guideline.dart';

/// Finds guideline references and suggests catalog entries for uncoded messages.
class RejectionParser {
  static final _reference = RegExp(
    r'(?<![\w.])(?:(guidelines?)(?:\s+|[ \t]*[:#][ \t]*))?'
    r'([a-z]\d+\.\d+|\d{1,2}(?:\.\d{1,2}){0,2}(?:[ \t]*\([a-z]{1,4}\))*)'
    r'(?![\w(]|\.\d)',
    caseSensitive: false,
  );
  static final _versionLabel = RegExp(
    r'\b(?:version|build|iOS|iPadOS|macOS|watchOS|tvOS)[ \t:#=]*v?[ \t]*$',
    caseSensitive: false,
  );
  static final _headerEnd = RegExp(r'[ \t]*(?:[-:–—]|\r?(?:\n|$))');

  static List<ParsedResult> parse(
    String rejectionMessage, {
    List<Guideline>? guidelinesCatalog,
  }) {
    if (rejectionMessage.trim().isEmpty) return const [];

    final catalog = {
      for (final guideline in guidelinesCatalog ?? const <Guideline>[])
        _normalize(guideline.code): guideline,
    };
    final results = <ParsedResult>[];
    final seen = <String>{};
    for (final match in _reference.allMatches(rejectionMessage)) {
      final code = _normalize(match.group(2)!);
      final exact = catalog[code];
      final guideline = exact ?? _findParent(code, catalog);
      if (match.group(1) == null) {
        if (!code.contains('.')) continue;
        final contextStart = match.start < 40 ? 0 : match.start - 40;
        final prefix = rejectionMessage.substring(contextStart, match.start);
        if (_versionLabel.hasMatch(prefix)) continue;
        if (guideline == null && !_isHeader(rejectionMessage, match)) continue;
      }
      if (!seen.add(code)) continue;

      final matchType = switch ((exact, guideline)) {
        (Guideline(), _) => GuidelineMatch.exact,
        (_, Guideline()) => GuidelineMatch.parent,
        _ => GuidelineMatch.unlisted,
      };
      results.add(
        ParsedResult(code: code, guideline: guideline, matchType: matchType),
      );
    }

    if (results.isNotEmpty) return results;
    return _matchKeywords(rejectionMessage, catalog);
  }

  static String _normalize(String code) {
    final normalized = code.replaceAll(RegExp(r'\s+'), '').toLowerCase();
    return normalized.startsWith('c')
        ? 'C${normalized.substring(1)}'
        : normalized;
  }

  static bool _isHeader(String message, RegExpMatch match) {
    final lineStart = message.lastIndexOf('\n', match.start) + 1;
    final prefix = message.substring(lineStart, match.start).trim();
    return (prefix.isEmpty || prefix == '-' || prefix == '•') &&
        _headerEnd.matchAsPrefix(message, match.end) != null;
  }

  static Guideline? _findParent(String code, Map<String, Guideline> catalog) {
    var current = code;
    while (true) {
      final suffixStart = current.lastIndexOf('(');
      final end = suffixStart >= 0 ? suffixStart : current.lastIndexOf('.');
      if (end < 0) return null;
      current = current.substring(0, end);
      final parent = catalog[current];
      if (parent != null) return parent;
    }
  }

  static List<ParsedResult> _matchKeywords(
    String message,
    Map<String, Guideline> catalog,
  ) {
    final matches = <(String, int)>[];
    for (final entry in catalog.entries) {
      var score = 0;
      for (final keyword in entry.value.keywords) {
        if (keyword.isEmpty) continue;
        final pattern = RegExp(
          '\\b${RegExp.escape(keyword)}\\b',
          caseSensitive: false,
        );
        if (pattern.hasMatch(message)) score += keyword.split(' ').length;
      }
      if (score > 0) matches.add((entry.key, score));
    }
    matches.sort((a, b) {
      final byScore = b.$2.compareTo(a.$2);
      return byScore == 0 ? a.$1.compareTo(b.$1) : byScore;
    });
    return [
      for (final (code, _) in matches.take(3))
        ParsedResult(
          code: code,
          guideline: catalog[code],
          matchType: GuidelineMatch.keyword,
        ),
    ];
  }
}

enum GuidelineMatch { exact, parent, keyword, unlisted }

class ParsedResult {
  const ParsedResult({
    required this.code,
    required this.guideline,
    required this.matchType,
  });

  final String code;
  final Guideline? guideline;
  final GuidelineMatch matchType;
}
