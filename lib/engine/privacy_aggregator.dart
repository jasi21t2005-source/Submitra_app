import '../data/models/project.dart';
import '../data/models/sdk.dart';
import '../data/models/data_practice.dart';
import '../core/strings.dart';

/// Aggregates and merges data practices from SDK catalog and developer's own data.
/// Input: Project + catalog. Output: merged list of DataPractice.
/// Merge rule: same dataType → union of purposes, linked = any, tracking = any, optional = all.
/// Keep sources list for "why" display.
class PrivacyAggregator {
  /// Merge SDK practices with owner data practices.
  /// Returns a merged list keyed by dataType.
  static Map<String, DataPractice> merge(
      Project project, List<Sdk> sdkCatalog) {
    // Collect all practices: SDK practices + own data
    final allPractices = <DataPractice>[];

    // Add SDK practices
    for (final sdkId in project.sdkIds) {
      final sdk = sdkCatalog.firstWhere(
        (s) => s.id == sdkId,
        orElse: () => Sdk(
          id: sdkId,
          name: sdkId,
          vendor: 'Unknown',
          category: 'unknown',
          practices: [],
          notes: '',
        ),
      );
      allPractices.addAll(sdk.practices);
    }

    // Add own data practices
    allPractices.addAll(project.ownData);

    // Group by dataType and merge
    final grouped = <String, List<DataPractice>>{};
    for (final practice in allPractices) {
      if (grouped[practice.dataType] == null) {
        grouped[practice.dataType] = [];
      }
      grouped[practice.dataType]!.add(practice);
    }

    // Merge each group
    final merged = <String, DataPractice>{};
    grouped.forEach((dataType, practices) {
      merged[dataType] = DataPractice.merge(practices);
    });

    return merged;
  }

  /// Get the three App Store groups: "Data Used to Track You", "Data Linked to You", "Data Not Linked to You".
  /// Based on the aggregated and merged practices.
  static Map<String, List<DataPractice>> getAppStoreGroups(
      Map<String, DataPractice> mergedPractices) {
    final dataToTrack = <DataPractice>[];
    final dataLinked = <DataPractice>[];
    final dataNotLinked = <DataPractice>[];

    mergedPractices.forEach((dataType, practice) {
      if (practice.usedForTracking) {
        dataToTrack.add(practice);
      }
      if (practice.linkedToUser) {
        dataLinked.add(practice);
      } else {
        dataNotLinked.add(practice);
      }
    });

    // Also include anything tracking but not linked in "Data Not Linked" if not already there
    // App Store Connect logic: 
    // - "Data Used to Track You": purposes tracking
    // - "Data Linked to You": linkedToUser=true
    // - "Data Not Linked to You": everything else

    return {
      'Data Used to Track You': dataToTrack,
      'Data Linked to You': dataLinked,
      'Data Not Linked to You': dataNotLinked,
    };
  }

  /// Build the App Store privacy label structure.
  /// Output matches App Store Connect's flow:
  /// "Do you or your third-party partners collect data? → Yes/No"
  /// Then per data type: purposes, linked?, tracking?
  static Map<String, dynamic> buildAppStoreLabel(
      Map<String, DataPractice> mergedPractices) {
    final groups = getAppStoreGroups(mergedPractices);

    // Determine if any collection at all
    final hasAnyCollection = mergedPractices.isNotEmpty;
    final hasTracking = mergedPractices.values.any((p) => p.usedForTracking);
    final hasLinked = mergedPractices.values.any((p) => p.linkedToUser);

    // Build per-data-type step list
    final steps = <Map<String, dynamic>>[];
    mergedPractices.forEach((dataType, practice) {
      steps.add({
        'dataType': dataType,
        'purposes': practice.purposes,
        'linked': practice.linkedToUser,
        'tracking': practice.usedForTracking,
      });
    });

    return {
      'hasAnyCollection': hasAnyCollection,
      'hasTracking': hasTracking,
      'hasLinked': hasLinked,
      'groups': groups,
      'steps': steps,
      'summary': _buildSummary(mergedPractices),
    };
  }

  /// Build human-readable summary for the App Store label.
  static String _buildSummary(
      Map<String, DataPractice> mergedPractices) {
    if (mergedPractices.isEmpty) {
      return 'Data Not Collected';
    }

    final parts = <String>[];
    mergedPractices.forEach((dataType, practice) {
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

  /// Check if the overall result is "Data Not Collected".
  static bool get isDataNotCollected =>
      // If no practices at all, it's "Data Not Collected"
      true; // Will be determined by actual data
}