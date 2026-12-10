import '../core/strings.dart';

/// A guideline entry from guidelines.json.
class Guideline {
  final String code; // e.g. "5.1.1(v)", "2.3.1", etc.
  final String title;
  final String summary; // 2-3 sentences, original wording
  final List<String> commonCauses; // 3-5 bullets
  final List<String> fixSteps; // 3-6 bullets
  final String replyTemplate; // short polite resolution center reply with {appName} placeholder
  final List<String> keywords; // for fuzzy matching
  final String officialUrl; // https://developer.apple.com/app-store/review/guidelines/

  Guideline({
    required this.code,
    required this.title,
    required this.summary,
    required this.commonCauses,
    required this.fixSteps,
    required this.replyTemplate,
    required this.keywords,
    required this.officialUrl,
  });

  factory Guideline.fromMap(Map<String, dynamic> map) => Guideline(
    code: map['code'] ?? '',
    title: map['title'] ?? '',
    summary: map['summary'] ?? '',
    commonCauses: _listFrom(map['commonCauses']),
    fixSteps: _listFrom(map['fixSteps']),
    replyTemplate: map['replyTemplate'] ?? '',
    keywords: _listFrom(map['keywords']),
    officialUrl: map['officialUrl'] ?? '',
  );

  Map<String, dynamic> toMap() => {
    'code': code,
    'title': title,
    'summary': summary,
    'commonCauses': commonCauses,
    'fixSteps': fixSteps,
    'replyTemplate': replyTemplate,
    'keywords': keywords,
    'officialUrl': officialUrl,
  };

  @override
  String toString() => 'Guideline{$code: $title}';

  /// Parse guideline code into its components.
  /// Returns (mainCode, subCode) e.g. ("5.1.1", "(v)") or ("2.3", null)
  String get mainCode {
    // Extract the part before any parenthetical
    final match = RegExp(r'^(\d+\.\d+(?:\.\d+)?)').firstMatch(code);
    return match != null ? match.group(1) ?? code : code;
  }

  String? get subCode {
    // Extract parenthetical part
    final match = RegExp(r'\(([a-z]+)\)').firstMatch(code);
    return match != null ? match.group(1) : null;
  }

  /// Get the parent guideline code (e.g. "5.1.1(v)" → "5.1.1", "5.1.1" → "5.1")
  String get parentCode {
    // Remove any trailing (x) and then trim to two-part code
    final base = code.replaceAll(RegExp(r'\([a-z]+\)'), '').trim();
    final parts = base.split('.');
    if (parts.length >= 2) {
      return '${parts[0]}.${parts[1]}';
    }
    return base;
  }

  /// Check if this guideline matches a parent code.
  bool matchesParent(String parent) => parentCode == parent;

  /// Get display text for the guideline code.
  String getDisplayCode(BuildContext context) {
    // In a real app, this might localize the display
    return code;
  }
}

List<String> _listFrom(dynamic list) {
  if (list == null) return [];
  if (list is String) return [list];
  return List<String>.from(list);
}