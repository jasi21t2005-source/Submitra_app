import 'package:flutter/material.dart';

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

  String get mainCode {
    final match = RegExp(r'^(\d+\.\d+(?:\.\d+)?)').firstMatch(code);
    return match != null ? match.group(1) ?? code : code;
  }

  String? get subCode {
    final match = RegExp(r'\(([a-z]+)\)').firstMatch(code);
    return match != null ? match.group(1) : null;
  }

  String get parentCode {
    final base = code.replaceAll(RegExp(r'\([a-z]+\)'), '').trim();
    final parts = base.split('.');
    if (parts.length >= 2) {
      return '${parts[0]}.${parts[1]}';
    }
    return base;
  }

  bool matchesParent(String parent) => parentCode == parent;

  String getDisplayCode(BuildContext context) {
    return code;
  }
}

List<String> _listFrom(dynamic list) {
  if (list == null) return [];
  if (list is String) return [list];
  return List<String>.from(list);
}
