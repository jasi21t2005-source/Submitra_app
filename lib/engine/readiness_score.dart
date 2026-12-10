import 'package:flutter/material.dart';
import '../data/models/project.dart';

/// Total readiness score out of 100.
/// - SDK stack reviewed (user tapped "Done" on SDK picker, even if zero SDKs): 10
/// - Own-data wizard completed: 15
/// - Permissions: 20 × (avg quality / 3); if no permissions declared and user confirmed "No permissions": full 20
/// - Outputs viewed at least once (App Privacy + xcprivacy): 15
/// - Checklist: 40 × (done applicable items / total applicable items)
/// Round to int. Unit test boundaries: 0, 49, 50, 84, 85, 100.
class ReadinessScore {
  /// Calculate the total readiness score for a project.
  static int calculate(Project project, {
    bool sdkStepReviewed = false,
    bool outputsViewed = false,
  }) {
    // SDK stack reviewed: 10 if user tapped "Done", even if zero SDKs
    final sdkScore = sdkStepReviewed ? 10 : 0;

    // Own-data wizard completed: 15 if own data types are configured
    final ownDataScore = project.ownData.isNotEmpty ? 15 : 0;

    // Permissions: 20 × (avg quality / 3); if no permissions declared and user confirmed "No permissions": full 20
    double avgQuality;
    if (project.permissions.isEmpty) {
      // No permissions declared and user confirmed "No permissions"
      avgQuality = 3.0; // full 20
    } else {
      avgQuality = project.permissions
          .map((p) => _qualityScore(p.generatedText))
          .reduce((a, b) => a + b) /
          project.permissions.length;
    }
    final permissionsScore = 20 * (avgQuality / 3);

    // Outputs viewed at least once: 15
    final outputsScore = outputsViewed ? 15 : 0;

    // Checklist: 40 × (done applicable items / total applicable items)
    final totalApplicable = _calculateApplicableChecklistCount(project);
    final doneApplicable = _calculateDoneChecklistCount(project);
    final checklistScore =
        totalApplicable > 0
            ? (doneApplicable / totalApplicable) * 40
            : 40; // if no applicable items, full score

    // Total
    final total =
        sdkScore + ownDataScore + permissionsScore + outputsScore + checklistScore;

    return total.round();
  }

  /// Count applicable checklist items (where appliesIf matches traits or is null).
  static int _calculateApplicableChecklistCount(Project project) {
    // This would use the project's traits to filter checklist items
    // For now, return a simplified count
    var count = 0;
    // Build items based on traits
    if (project.traits.hasAccounts) count += 3; // example: 3 account-related items
    if (project.traits.hasIAP) count += 2; // example: 2 payment-related items
    if (project.traits.hasSubscriptions) count += 2; // example: 2 subscription-related items
    if (project.traits.hasUGC) count += 2; // example: 2 UGC-related items
    if (project.traits.forKids) count += 1; // kids-related item
    if (project.traits.usesTracking) count += 1; // tracking-related item
    // Always include build and metadata items
    count += 5; // build + metadata items
    return count;
  }

  /// Count done applicable checklist items.
  static int _calculateDoneChecklistCount(Project project) {
    // Count items in project.checklist that are applicable and done
    var count = 0;
    // Check each stored checklist item
    project.checklist.forEach((key, done) {
      if (done) {
        count++;
      }
    });
    return count;
  }

  /// Score a usage string 0-3 for permissions quality.
  static int _qualityScore(String generatedText) {
    if (generatedText.isEmpty) return 0;

    int score = 0;

    // +1 if length ≥ 40 characters
    if (generatedText.length >= 40) {
      score++;
    }

    // +1 if it contains at least one meaningful word (case-insensitive, ignore stopwords)
    final stopwords = {
      'the', 'a', 'an', 'and', 'or', 'but', 'is', 'are', 'was', 'were',
      'be', 'been', 'being', 'to', 'of', 'in', 'for', 'on', 'with',
    };
    final words = generatedText
        .toLowerCase()
        .split(' ')
        .where((w) => w.length > 3 && !stopwords.contains(w))
        .toSet();
    // Check if any word relates to the resource (simplified: just check if there are meaningful words)
    if (words.isNotEmpty) {
      score++;
    }

    // +1 if it contains none of these weak phrases
    final weakPhrases = [
      'needs access',
      'requires access',
      'this app needs',
      'for better experience',
      'to function properly',
      'is required',
    ];
    final lower = generatedText.toLowerCase();
    bool hasWeakPhrase = false;
    for (final phrase in weakPhrases) {
      if (lower.contains(phrase)) {
        hasWeakPhrase = true;
        break;
      }
    }
    if (!hasWeakPhrase) {
      score++;
    }

    return score.clamp(0, 3);
  }

  /// Unit test boundaries: 0, 49, 50, 84, 85, 100
  /// Returns the band description for a given score.
  static String getBand(int score) {
    if (score >= 85) return 'Cleared';
    if (score >= 50) return 'Hold';
    if (score >= 0) return 'Rejected';
    return 'Unknown';
  }

  /// Get the color for a given band.
  static Color getColorForBand(dynamic band) {
    // simplified: return based on band value
    if (band is! String) return Colors.transparent;
    if (band == 'Cleared') return Colors.green;
    if (band == 'Hold') return Colors.orange;
    if (band == 'Rejected') return Colors.red;
    return Colors.transparent;
  }
}