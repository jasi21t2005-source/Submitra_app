import 'package:flutter/material.dart';
import '../core/strings.dart';

/// Score a usage string 0–3.
class PermissionQuality {
  static const Set<String> _stopwords = {
    'the', 'a', 'an', 'and', 'or', 'but', 'is', 'are', 'was', 'were',
    'be', 'been', 'being', 'to', 'of', 'in', 'for', 'on', 'with',
    'as', 'by', 'at', 'from', 'up', 'into', 'over', 'about',
  };

  static (int score, List<String> issues) scoreText({
    required String generatedText,
    required String featureDescription,
  }) {
    int score = 0;
    final issues = <String>[];

    if (generatedText.length >= 40) {
      score++;
    } else {
      issues.add(_tooShortIssue);
    }

    final meaningfulWords = _extractMeaningfulWords(featureDescription);
    final wordsInText = _extractMeaningfulWords(generatedText);
    final hasMeaningfulIntersection = meaningfulWords.any(
        (w) => wordsInText.contains(w));
    if (hasMeaningfulIntersection) {
      score++;
    } else {
      issues.add(_noFeatureMentionIssue);
    }

    final weakPhrases = _weakPhrases();
    final lowerText = generatedText.toLowerCase();
    bool hasWeakPhrase = false;
    for (final phrase in weakPhrases) {
      if (lowerText.contains(phrase)) {
        hasWeakPhrase = true;
        break;
      }
    }
    if (!hasWeakPhrase) {
      score++;
    } else {
      issues.add(_containsVaguePhraseIssue);
    }

    score = score.clamp(0, 3);
    return (score, issues);
  }

  static Set<String> _extractMeaningfulWords(String text) {
    return text
        .toLowerCase()
        .split(' ')
        .where((w) => w.length > 3 && !_stopwords.contains(w))
        .toSet();
  }

  static List<String> getIssues(int score, {required String featureDescription}) {
    final issues = <String>[];
    if (score <= 1) {
      issues.add(_tooShortIssue);
    }
    if (score < 3) {
      issues.add(_noFeatureMentionIssue);
    }
    final lower = featureDescription.toLowerCase();
    final weakPhrases = _weakPhrases();
    for (final phrase in weakPhrases) {
      if (lower.contains(phrase)) {
        issues.add(_containsVaguePhraseIssue);
        break;
      }
    }
    return issues;
  }

  static String getQualityLabel(int score) {
    switch (score) {
      case 0:
      case 1:
        return qualityWeak;
      case 2:
        return qualityOkay;
      case 3:
        return qualityStrong;
      default:
        return qualityWeak;
    }
  }

  static Color getQualityColor(int score) {
    if (score >= 3) return const Color(0xFF128A5A);
    if (score >= 2) return const Color(0xFFC77D00);
    return const Color(0xFFD63B3B);
  }

  static const _tooShortIssue = 'Too short (less than 40 characters)';
  static const _noFeatureMentionIssue = "Doesn't mention the feature";
  static const _containsVaguePhraseIssue = "Contains vague phrase 'needs access'";

  static List<String> _weakPhrases() => [
    'needs access',
    'requires access',
    'this app needs',
    'for better experience',
    'to function properly',
    'is required',
  ];
}
