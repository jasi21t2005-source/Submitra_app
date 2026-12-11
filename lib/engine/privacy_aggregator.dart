import '../data/models/project.dart' hide DataPractice;
import '../data/models/sdk.dart';
import '../data/models/data_practice.dart';
import '../core/strings.dart';

/// Aggregates and merges data practices from SDK catalog and developer's own data.
class PrivacyAggregator {
  static Map<String, DataPractice> merge(
      Project project, List<Sdk> sdkCatalog) {
    final allPractices = <DataPractice>[];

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

    allPractices.addAll(project.ownData);

    final grouped = <String, List<DataPractice>>{};
    for (final practice in allPractices) {
      if (grouped[practice.dataType] == null) {
        grouped[practice.dataType] = [];
      }
      grouped[practice.dataType]!.add(practice);
    }

    final merged = <String, DataPractice>{};
    grouped.forEach((dataType, practices) {
      merged[dataType] = DataPractice.merge(practices);
    });

    return merged;
  }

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

    return {
      'Data Used to Track You': dataToTrack,
      'Data Linked to You': dataLinked,
      'Data Not Linked to You': dataNotLinked,
    };
  }

  static Map<String, dynamic> buildAppStoreLabel(
      Map<String, DataPractice> mergedPractices) {
    final groups = getAppStoreGroups(mergedPractices);

    final hasAnyCollection = mergedPractices.isNotEmpty;
    final hasTracking = mergedPractices.values.any((p) => p.usedForTracking);
    final hasLinked = mergedPractices.values.any((p) => p.linkedToUser);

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

  static bool get isDataNotCollected => true;
}
