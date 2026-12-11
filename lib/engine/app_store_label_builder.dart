import '../data/models/project.dart';
import '../data/models/sdk.dart';
import '../data/models/data_practice.dart';
import 'privacy_aggregator.dart';
import '../core/strings.dart';

/// Output a structure with 3 groups exactly like the App Store card:
/// **Data Used to Track You**, **Data Linked to You**, **Data Not Linked to You**
class AppStoreLabelBuilder {
  static Map<String, dynamic> build(Project project, List<Sdk> sdkCatalog) {
    final merged = PrivacyAggregator.merge(project, sdkCatalog);
    final groups = PrivacyAggregator.getAppStoreGroups(merged);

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

    final hasAny = merged.isNotEmpty;
    final hasTracking = merged.values.any((p) => p.usedForTracking);
    final hasLinked = merged.values.any((p) => p.linkedToUser);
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
