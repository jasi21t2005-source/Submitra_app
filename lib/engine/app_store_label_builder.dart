import '../data/models/project.dart';
import '../data/models/sdk.dart';
import '../core/strings.dart';

/// Output a structure with 3 groups exactly like the App Store card:
/// **Data Used to Track You**, **Data Linked to You**, **Data Not Linked to You**
/// And a step list matching App Store Connect's flow.
/// If no practices → result is "Data Not Collected".
class AppStoreLabelBuilder {
  /// Build the label structure from a project and SDK catalog.
  static Map<String, dynamic> build(Project project, List<Sdk> sdkCatalog) {
    // Aggregate and merge practices
    final merged = PrivacyAggregator.merge(project, sdkCatalog);

    // Get the three groups
    final groups = PrivacyAggregator.getAppStoreGroups(merged);

    // Build the step list
    final steps = <Map<String, dynamic>>[];
    merged.forEach((dataType, practice) {
      steps.add({
        'dataType': dataType,
        'purposes': practice.purposes,
        'linked': practice.linkedToUser,
        'tracking': practice.usedForTracking,
        'displayName': practice.getDisplayName(),
      });
    });

    // Determine overall status
    final hasAny = merged.isNotEmpty;
    final hasTracking = merged.values.any((p) => p.usedForTracking);
    final hasLinked = merged.values.any((p) => p.linkedToUser);

    // If no practices at all → "Data Not Collected"
    final isDataNotCollected = !hasAny;

    return {
      'isDataNotCollected': isDataNotCollected,
      'groups': groups,
      'steps': steps,
      'hasTracking': hasTracking,
      'hasLinked': hasLinked,
      'summary': _buildSummary(merged),
      'reviewedOn': '2026-12-10',
    };
  }

  /// Build human-readable summary string.
  static String _buildSummary(Map<String, DataPractice> merged) {
    if (merged.isEmpty) {
      return 'Data Not Collected';
    }

    final parts = <String>[];
    merged.forEach((dataType, practice) {
      final typeName = practice.getDisplayName();
      final linkedText = practice.linkedToUser ? 'Linked to you' : 'Not linked to you';
      final purposesText =
          practice.purposes.isNotEmpty
              ? practice.purposes.join(', ')
              : 'No specific purposes';
      parts.add('$typeName ($linkedText; $purposesText)');
    });

    return parts.join('. ');
  }
}