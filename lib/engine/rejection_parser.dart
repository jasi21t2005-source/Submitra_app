import 'dart:convert';
import '../data/models/guideline.dart';
import 'package:flutter/material.dart';
import '../core/strings.dart';

/// Parse Apple's rejection message to detect guideline numbers.
/// Regex for guideline codes: (?:Guideline\s*)?(\d\.\d{1,2}(?:\.\d{1,2})?(?:\([a-z]{1,4}\))?)
/// Deduplicate, keep order of appearance, match against guidelines.json.
/// If no code found, keyword scoring against keywords; return top 3 with "Possible match" label.
class RejectionParser {
  /// Regex pattern for guideline codes.
  static const guidelinePattern =
      r'(?:Guideline\s*)?(\d\.\d{1,2}(?:\.\d{1,2})?(?:\([a-z]{1,4}\))?)';

  /// Parse a rejection message and return matched guidelines.
  /// Returns a list of matched guideline entries with scores and labels.
  static List<ParsedResult> parse(String rejectionMessage,
      {List<Guideline>? guidelinesCatalog}) {
    final extractedCodes = <String>{};

    // Find all guideline codes in the message
    final regex = RegExp(guidelinePattern);
    final matches = regex.allMatches(rejectionMessage);

    for (final match in matches) {
      if (match.group(1) != null) {
        extractedCodes.add(match.group(1)!);
      }
    }

    // Deduplicate while keeping order
    final uniqueCodes = <String>[];
    for (final code in extractedCodes) {
      if (!uniqueCodes.contains(code)) {
        uniqueCodes.add(code);
      }
    }

    // Try to match against guidelines catalog
    final matched = <ParsedResult>[];

    for (final code in uniqueCodes) {
      // First try exact match
      final exact = guidelinesCatalog?.firstWhere(
            (g) => g.code == code,
            orElse: () => Guideline(
              code: code,
              title: code,
              summary: '',
              commonCauses: [],
              fixSteps: [],
              replyTemplate: '',
              keywords: [],
              officialUrl: '',
            ),
          );

      if (exact.code?.isNotEmpty == true && exact.code != code) {
        // Try parent code match (e.g. 5.1.1(v) → 5.1.1)
        final parentCode = _parentCode(code);
        final parentMatch = guidelinesCatalog?.firstWhere(
              (g) => g.code == parentCode || g.parentCode == parentCode,
              orElse: () => Guideline(code: parentCode, title: parentCode, summary: '', commonCauses: [], fixSteps: [], replyTemplate: '', keywords: [], officialUrl: ''),
            );
        if (parentMatch.code?.isNotEmpty == true) {
          matched.add(ParsedResult(
            guideline: parentMatch,
            matchType: 'parentCode',
            code: parentCode,
          ));
          continue;
        }
      }

      if (exact.code.isNotEmpty) {
        matched.add(ParsedResult(
          guideline: exact,
          matchType: 'exact',
          code: code,
        ));
      }
    }

    // If no codes matched, do keyword scoring
    if (matched.isEmpty) {
      final keywordMatches = _keywordMatch(rejectionMessage, guidelinesCatalog);
      matched.addAll(keywordMatches);
    }

    // Deduplicate by guideline code
    final seen = <String>{};
    final result = <ParsedResult>[];
    for (final r in matched) {
      if (!seen.contains(r.guideline.code)) {
        seen.add(r.guideline.code);
        result.add(r);
      }
    }

    // If still nothing, return empty state result
    if (result.isEmpty) {
      result.add(ParsedResult(
        guideline: Guideline(
          code: '',
          title: 'No guideline number found',
          summary: 'No guideline number found in the rejection message.',
          commonCauses: [],
          fixSteps: [],
          replyTemplate: '',
          keywords: [],
          officialUrl: '',
        ),
        matchType: 'none',
        code: '',
        possible: true,
      ));
    }

    return result;
  }

  /// Get the parent code from a full guideline code.
  /// E.g. "5.1.1(v)" → "5.1.1", "5.1.1" → "5.1"
  static String _parentCode(String code) {
    // Remove parenthetical first
    final withoutParen = code.replaceAll(RegExp(r'\([a-z]+\)'), '').trim();
    // Get the first two parts
    final parts = withoutParen.split('.');
    if (parts.length >= 2) {
      return '${parts[0]}.${parts[1]}';
    }
    return withoutParen;
  }

  /// Keyword-based matching against guidelines.
  static List<ParsedResult> _keywordMatch(
      String rejectionMessage, List<Guideline>? catalog) {
    final lower = rejectionMessage.toLowerCase();
    final scores = <String, double>{};

    if (catalog == null) return [];

    for (final guideline in catalog) {
      var score = 0.0;
      // Check title
      if (guideline.title.toLowerCase().contains(lower)) {
        score += 10;
      }
      // Check summary
      if (guideline.summary.toLowerCase().contains(lower)) {
        score += 5;
      }
      // Check keywords
      for (final kw in guideline.keywords) {
        if (lower.contains(kw.toLowerCase())) {
          score += 3;
        }
      }
      if (score > 0) {
        scores[guideline.code] = score;
      }
    }

    // Sort by score descending and take top 3
    final sorted = scores.entries..sort((a, b) => b.compareTo(a));
    final result = <ParsedResult>[];
    int count = 0;
    for (final entry in sorted) {
      if (count >= 3) break;
      final guideline = catalog.firstWhere(
            (g) => g.code == entry.key,
            orElse: () => Guideline(code: entry.key, title: entry.key, summary: '', commonCauses: [], fixSteps: [], replyTemplate: '', keywords: [], officialUrl: ''),
      );
      result.add(ParsedResult(
        guideline: guideline,
        matchType: 'keyword',
        code: entry.key,
        score: entry.value,
        possible: true,
      ));
      count++;
    }

    return result;
  }
}

/// A parsed result from the rejection parser.
class ParsedResult {
  final Guideline guideline;
  final String matchType; // 'exact', 'parentCode', 'keyword', 'none'
  final String code;
  final double? score;
  final bool possible;

  ParsedResult({
    required this.guideline,
    required this.matchType,
    required this.code,
    this.score,
    this.possible = false,
  });

  @override
  String toString() =>
      'ParsedResult{$guideline.code: ${guideline.title}, match: $matchType}';
}