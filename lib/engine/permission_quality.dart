import 'package:flutter/material.dart';
import '../core/strings.dart';

/// Score a usage string 0–3:
/// +1 if length ≥ 40 characters
/// +1 if it contains at least one meaningful word from featureDescription (case-insensitive, ignore stopwords)
/// +1 if it contains none of these weak phrases: "needs access", "requires access", "this app needs", "for better experience", "to function properly", "is required"
/// Output: score + list of human-readable issues.
/// Labels: 0–1 "Weak" (rejected color), 2 "Okay" (hold), 3 "Strong" (cleared).
///
/// Generator: "{AppName} uses your {resource} to {featureDescription}."
/// Then the user can edit.
class PermissionQuality {
  /// Weak stopwords for feature word detection.
  static const Set<String> _stopwords = {
    'the', 'a', 'an', 'and', 'or', 'but', 'is', 'are', 'was', 'were',
    'be', 'been', 'being', 'to', 'of', 'in', 'for', 'on', 'with',
    'as', 'by', 'at', 'from', 'up', 'into', 'over', 'about',
  };

  /// Score the given generated text.
  /// Returns (score, issues) where score is 0-3.
  static (int score, List<String> issues) scoreText({
    required String generatedText,
    required String featureDescription,
  }) {
    int score = 0;
    final issues = <String>[];

    // +1 if length ≥ 40 characters
    if (generatedText.length >= 40) {
      score++;
    } else {
      issues.add(_tooShortIssue);
    }

    // +1 if it contains at least one meaningful word from featureDescription
    final meaningfulWords = _extractMeaningfulWords(featureDescription);
    final wordsInText = _extractMeaningfulWords(generatedText);
    final hasMeaningfulIntersection = meaningfulWords.any(
        (w) => wordsInText.contains(w));
    if (hasMeaningfulIntersection) {
      score++;
    } else {
      issues.add(_noFeatureMentionIssue);
    }

    // +1 if it contains none of these weak phrases
    final weakPhrases = _weakPhrases();
    final lowerText = generatedText.toLowerCase();
    bool hasWeakPhrase = false;
    for (final phrase in weakPhrases) {
      if (lowerText.contains(phrase)) {
        hasWeakPhrase = true;
        // Don't add duplicate issue; we'll add it specifically below
        break;
      }
    }
    if (!hasWeakPhrase) {
      score++;
    } else {
      issues.add(_containsVaguePhraseIssue);
    }

    // Clamp to 3
    score = score.clamp(0, 3);

    return (score, issues);
  }

  /// Extract meaningful words (non-stopwords, length > 3) from a description.
  static Set<String> _extractMeaningfulWords(String text) {
    final words = text
        .toLowerCase()
        .split(' ')
        .where((w) => w.length > 3 && !_stopwords.contains(w))
        .toSet();
    return words;
  }

  /// Get the issue list for a given score.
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

  /// Get quality label: 0-1 "Weak", 2 "Okay", 3 "Strong"
  static String getQualityLabel(int score) {
    switch (score) {
      case 0:
      case 1:
        return AppStrings.qualityWeak;
      case 2:
        return AppStrings.qualityOkay;
      case 3:
        return AppStrings.qualityStrong;
      default:
        return AppStrings.qualityWeak;
    }
  }

  /// Get quality color for a score.
  static Color getQualityColor(int score) {
    // return color based on score
    if (score >= 3) return Color(0xFF128A5A); // cleared
    if (score >= 2) return Color(0xFFC77D00); // hold
    return Color(0xFFD63B3B); // rejected
  }

  // Issue strings
  static const _tooShortIssue = 'Too short (less than 40 characters)';
  static const _noFeatureMentionIssue =
      "Doesn't mention the feature";
  static const _containsVaguePhraseIssue =
      "Contains vague phrase 'needs access'";

  /// Weak phrases that deduct a point.
  static List<String> _weakPhrases() => [
    'needs access',
    'requires access',
    'this app needs',
    'for better experience',
    'to function properly',
    'is required',
  ];
}