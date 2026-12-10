import 'dart:convert';
import 'dart:math';

import '../core/strings.dart';
import '../core/haptics.dart';

/// Store targets an app ships to.
enum StoreTarget { appStore, googlePlay }

/// App traits that drive checklist applicability.
class AppTraits {
  final bool hasAccounts;
  final bool thirdPartyLogin;
  final bool hasIAP;
  final bool hasSubscriptions;
  final bool hasAds;
  final bool hasUGC;
  final bool forKids;
  final bool usesTracking;

  const AppTraits({
    required this.hasAccounts,
    required this.thirdPartyLogin,
    required this.hasIAP,
    required this.hasSubscriptions,
    required this.hasAds,
    required this.hasUGC,
    required this.forKids,
    required this.usesTracking,
  });

  factory AppTraits.fromMap(Map<String, dynamic> map) => AppTraits(
    hasAccounts: map['hasAccounts'] ?? false,
    thirdPartyLogin: map['thirdPartyLogin'] ?? false,
    hasIAP: map['hasIAP'] ?? false,
    hasSubscriptions: map['hasSubscriptions'] ?? false,
    hasAds: map['hasAds'] ?? false,
    hasUGC: map['hasUGC'] ?? false,
    forKids: map['forKids'] ?? false,
    usesTracking: map['usesTracking'] ?? false,
  );

  Map<String, dynamic> toMap() => {
    'hasAccounts': hasAccounts,
    'thirdPartyLogin': thirdPartyLogin,
    'hasIAP': hasIAP,
    'hasSubscriptions': hasSubscriptions,
    'hasAds': hasAds,
    'hasUGC': hasUGC,
    'forKids': forKids,
    'usesTracking': usesTracking,
  };

  @override
  String toString() =>
      'AppTraits{hasAccounts: $hasAccounts, thirdPartyLogin: $thirdPartyLogin, hasIAP: $hasIAP, hasSubscriptions: $hasSubscriptions, hasAds: $hasAds, hasUGC: $hasUGC, forKids: $forKids, usesTracking: $usesTracking}';
}

/// Generated unique ID (UUID v4-like, local implementation).
String _generateId() {
  final rng = MersenneTwister();
  final uuid = StringBuffer();
  // Simplified UUID v4 format: xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx
  const chars = '0123456789abcdef';
  for (int i = 0; i < 8; i++) {
    uuid.write(chars[rng.nextInt(16)]);
  }
  uuid.write('-');
  for (int i = 0; i < 4; i++) {
    uuid.write(chars[rng.nextInt(16)]);
  }
  uuid.write('-');
  uuid.write('4'); // version 4
  for (int i = 0; i < 3; i++) {
    uuid.write(chars[rng.nextInt(16)]);
  }
  uuid.write('-');
  // y should be 8, a, b, or c
  final y = rng.nextInt(4);
  uuid.write(chars[y * 2 + 8]);
  for (int i = 0; i < 3; i++) {
    uuid.write(chars[rng.nextInt(16)]);
  }
  uuid.write('-');
  for (int i = 0; i < 12; i++) {
    uuid.write(chars[rng.nextInt(16)]);
  }
  return uuid.toString();
}

/// Data practice from SDK or own code.
class DataPractice {
  final String dataType; // e.g. "email_address"
  final Set<String> purposes; // Apple purpose ids
  final bool linkedToUser;
  final bool usedForTracking;
  final bool optional; // for Play "required vs optional"
  final String source; // "own" or sdk id

  DataPractice({
    required this.dataType,
    required this.purposes,
    required this.linkedToUser,
    required this.usedForTracking,
    required this.optional,
    required this.source,
  });

  factory DataPractice.fromMap(Map<String, dynamic> map) => DataPractice(
    dataType: map['dataType'] ?? '',
    purposes: _setFromList(map['purposes'] ?? []),
    linkedToUser: map['linkedToUser'] ?? false,
    usedForTracking: map['usedForTracking'] ?? false,
    optional: map['optional'] ?? false,
    source: map['source'] ?? 'sdk',
  );

  Map<String, dynamic> toMap() => {
    'dataType': dataType,
    'purposes': purposes.toList(),
    'linkedToUser': linkedToUser,
    'usedForTracking': usedForTracking,
    'optional': optional,
    'source': source,
  };

  @override
  String toString() =>
      'DataPractice{$dataType, purposes: $purposes, linked: $linkedToUser, tracking: $usedForTracking, optional: $optional, source: $source}';

  /// Check if this practice involves tracking.
  bool get isTracking => usedForTracking || purposes.contains('analytics');

  /// Get display name for the data type.
  String getDisplayName(BuildContext context) {
    // Would use a lookup map; for now return the dataType
    return dataType;
  }
}

/// Permission entry for iOS Info.plist and AndroidManifest.
class PermissionEntry {
  final String capabilityId; // e.g. "camera"
  final String featureDescription; // what the user does with it
  final String generatedText; // final usage string (editable)

  PermissionEntry({
    required this.capabilityId,
    required this.featureDescription,
    required this.generatedText,
  });

  factory PermissionEntry.fromMap(Map<String, dynamic> map) => PermissionEntry(
    capabilityId: map['capabilityId'] ?? '',
    featureDescription: map['featureDescription'] ?? '',
    generatedText: map['generatedText'] ?? '',
  );

  Map<String, dynamic> toMap() => {
    'capabilityId': capabilityId,
    'featureDescription': featureDescription,
    'generatedText': generatedText,
  };

  @override
  String toString() =>
      'PermissionEntry{$capabilityId, feature: $featureDescription, generated: $generatedText}';
}

/// Checklist item.
class ChecklistItem {
  final String id;
  final String title;
  final String? section;
  final String? why; // 1-3 sentences
  final String? guideline; // optional guideline code
  final bool appliesIf; // optional trait key

  ChecklistItem({
    required this.id,
    required this.title,
    this.section,
    this.why,
    this.guideline,
    this.appliesIf,
  });

  factory ChecklistItem.fromMap(Map<String, dynamic> map) => ChecklistItem(
    id: map['id'] ?? '',
    title: map['title'] ?? '',
    section: map['section'],
    why: map['why'],
    guideline: map['guideline'],
    appliesIf: map['appliesIf'],
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'section': section,
    'why': why,
    'guideline': guideline,
    'appliesIf': appliesIf,
  };

  @override
  String toString() =>
      'ChecklistItem{$id, $title, section: $section, guideline: $guideline}';
}

/// Project model.
class Project {
  final String id;
  final String name;
  final String? bundleId;
  final Set<StoreTarget> stores;
  final AppTraits traits;
  final Set<String> sdkIds;
  final List<DataPractice> ownData;
  final List<PermissionEntry> permissions;
  final Map<String, bool> checklist; // itemId -> done
  final DateTime createdAt;
  final DateTime updatedAt;
  final String colorTag; // one of: signal, cleared, info, rejected

  Project({
    required this.id,
    required this.name,
    this.bundleId,
    required this.stores,
    required this.traits,
    required this.sdkIds,
    required this.ownData,
    required this.permissions,
    required this.checklist,
    required this.createdAt,
    required this.updatedAt,
    required this.colorTag,
  });

  factory Project.fromMap(Map<String, dynamic> map) => Project(
    id: map['id'] ?? _generateId(),
    name: map['name'] ?? '',
    bundleId: map['bundleId'],
    stores: _storeTargetsFromMap(map['stores']),
    traits: AppTraits.fromMap(map['traits']),
    sdkIds: List<String>.from(map['sdkIds'] ?? []),
    ownData: (map['ownData'] as List<dynamic>?)
        ?.map((e) => DataPractice.fromMap(e as Map<String, dynamic>))
        .toList() ?? [],
    permissions: (map['permissions'] as List<dynamic>?)
        ?.map((e) => PermissionEntry.fromMap(e as Map<String, dynamic>))
        .toList() ?? [],
    checklist: _checklistFromMap(map['checklist']),
    createdAt: map['createdAt'] != null
        ? DateTime.parse(map['createdAt'] as String)
        : DateTime.now(),
    updatedAt: map['updatedAt'] != null
        ? DateTime.parse(map['updatedAt'] as String)
        : DateTime.now(),
    colorTag: map['colorTag'] ?? 'signal',
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'bundleId': bundleId,
    'stores': storesToMap(stores),
    'traits': traits.toMap(),
    'sdkIds': sdkIds.toList(),
    'ownData': ownData.map((e) => e.toMap()).toList(),
    'permissions': permissions.map((e) => e.toMap()).toList(),
    'checklist': checklist.map((k, v) => MapEntry(k, v)).toMap(),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'colorTag': colorTag,
  };

  /// Convert StoreTarget set to map for Hive serialization.
  static Map<String, dynamic> storesToMap(Set<StoreTarget> stores) {
    return {'appStore': stores.contains(StoreTarget.appStore), 'googlePlay': stores.contains(StoreTarget.googlePlay)};
  }

  /// Parse StoreTarget set from map.
  static Set<StoreTarget> _storeTargetsFromMap(dynamic map) {
    if (map == null) return {};
    final set = {};
    if (map['appStore'] == true) set.add(StoreTarget.appStore);
    if (map['googlePlay'] == true) set.add(StoreTarget.googlePlay);
    return set;
  }

  /// Parse checklist Map<dynamic, dynamic> to Map<String, bool>.
  static Map<String, bool> _checklistFromMap(dynamic map) {
    if (map == null) return {};
    final result = <String, bool>{};
    if (map is Map) {
      map.forEach((k, v) => result[k] = v as bool);
    }
    return result;
  }

  /// Get applicable checklist items based on traits.
  List<ChecklistItem> getApplicableItems(List<ChecklistItem> allItems) {
    if (appliesIf == null) return allItems;
    return allItems.where((item) => item.appliesIf == traitsToString()).toList();
  }

  /// Convert AppTraits to a string for matching.
  String traitsToString() {
    final parts = <String>[];
    if (traits.hasAccounts) parts.add('hasAccounts');
    if (traits.thirdPartyLogin) parts.add('thirdPartyLogin');
    if (traits.hasIAP) parts.add('hasIAP');
    if (traits.hasSubscriptions) parts.add('hasSubscriptions');
    if (traits.hasAds) parts.add('hasAds');
    if (traits.hasUGC) parts.add('hasUGC');
    if (traits.forKids) parts.add('forKids');
    if (traits.usesTracking) parts.add('usesTracking');
    return parts.join(',');
  }

  /// Get the stamp color for this project's readiness score.
  Color getStampColor(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    if (readinessScore >= 85) return colors.cleared;
    if (readinessScore >= 50) return colors.hold;
    return colors.rejected;
  }

  /// Calculate readiness score (0-100).
  int get readinessScore {
    // Total: 100
    // SDK stack reviewed: 10
    // Own-data wizard completed: 15
    // Permissions: 20 × (avg quality / 3)
    // Outputs viewed: 15
    // Checklist: 40 × (done applicable / total applicable)
    final totalApplicable = _calculateApplicableChecklistCount();
    final doneApplicable = checklist.values.where((done) => done).length;
    final checklistScore = totalApplicable > 0
        ? (doneApplicable / totalApplicable).clamp(0, 1) * 40
        : 40; // if no applicable items, full score

    // Determine if SDK step is reviewed (user tapped "Done")
    final sdkReviewed = sdkIds.isNotEmpty || _isSdkStepReviewed();

    // Determine if outputs viewed
    final outputsViewed = _isOutputsViewed();

    // Own data completed
    final ownDataCompleted = ownData.isNotEmpty;

    // Permissions quality
    final avgQuality = _averagePermissionQuality();

    final sdkScore = sdkReviewed ? 10 : 0;
    final ownDataScore = ownDataCompleted ? 15 : 0;
    final permissionsScore = 20 * (avgQuality / 3);
    final outputsScore = outputsViewed ? 15 : 0;
    final checklistScoreVal = checklistScore;

    return (sdkScore + ownDataScore + permissionsScore + outputsScore + checklistScoreVal).round();
  }

  int _calculateApplicableChecklistCount() {
    // Count items where appliesIf matches traits or is null
    var count = 0;
    for (final item in _allChecklistItems()) {
      if (item.appliesIf == null || item.appliesIf == traitsToString()) {
        count++;
      }
    }
    return count;
  }

  List<ChecklistItem> _allChecklistItems() {
    // Return all possible checklist items; each screen has its own list
    return [];
  }

  bool _isSdkStepReviewed() {
    // Check if user has marked SDK step as reviewed
    // This would be stored in settings
    return sdkIds.isNotEmpty; // simplified
  }

  bool _isOutputsViewed() {
    // Check if outputs have been viewed at least once
    // This would be stored in settings
    return false; // simplified
  }

  double _averagePermissionQuality() {
    if (permissions.isEmpty) return 3.0; // No permissions → full 20
    final total = permissions.map((p) => _qualityScore(p.generatedText)).reduce((a, b) => a + b);
    return total / permissions.length;
  }

  /// Score a usage string 0–3:
  /// +1 if length ≥ 40 characters
  /// +1 if it contains at least one meaningful word from featureDescription (case-insensitive, ignore stopwords)
  /// +1 if it contains none of these weak phrases: "needs access", "requires access", "this app needs", "for better experience", "to function properly", "is required"
  int _qualityString(String text) {
    if (text.isEmpty) return 0;

    int score = 0;

    // +1 if length ≥ 40 characters
    if (text.length >= 40) {
      score++;
    }

    // +1 if it contains at least one meaningful word from featureDescription
    // (the featureDescription is embedded in the generated text conceptually)
    // For now, check if text has enough words
    final words = text.split(' ').where((w) => w.length > 3).toSet();
    final stopwords = {
      'the', 'a', 'an', 'and', 'or', 'but', 'is', 'are', 'was', 'were',
      'be', 'been', 'being', 'to', 'of', 'in', 'for', 'on', 'with',
    };
    final meaningful = words.where((w) => !stopwords.contains(w.toLowerCase())).toSet();
    if (meaningful.isNotEmpty) {
      score++;
    }

    // +1 if it contains none of these weak phrases
    final weakPhrases = {
      'needs access',
      'requires access',
      'this app needs',
      'for better experience',
      'to function properly',
      'is required',
    };
    final lowerText = text.toLowerCase();
    bool hasWeakPhrase = false;
    for (final phrase in weakPhrases) {
      if (lowerText.contains(phrase)) {
        hasWeakPhrase = true;
        break;
      }
    }
    if (!hasWeakPhrase) {
      score++;
    }

    return score.clamp(0, 3);
  }

  /// Get human-readable issues from quality score.
  List<String> _getIssues(int score, {required String featureDescription}) {
    final issues = <String>[];
    if (score <= 1) {
      issues.add('Too short (less than 40 characters)');
    }
    if (score < 3) {
      issues.add("Doesn't mention the feature");
    }
    if (score < 3) {
      final lower = featureDescription.toLowerCase();
      final weakPhrases = {
        'needs access',
        'requires access',
        'this app needs',
        'for better experience',
        'to function properly',
        'is required',
      };
      for (final phrase in weakPhrases) {
        if (lower.contains(phrase)) {
          issues.add("Contains vague phrase '$phrase'");
        }
      }
    }
    return issues;
  }

  /// Get quality label: 0-1 "Weak" (rejected), 2 "Okay" (hold), 3 "Strong" (cleared)
  String getQualityLabel(int score) {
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

  /// Get quality color for a score.
  Color getQualityColor(BuildContext context, int score) {
    final colors = SubmitraTheme.of(context).colors;
    if (score >= 3) return colors.cleared;
    if (score >= 2) return colors.hold;
    return colors.rejected;
  }

  /// Get the color tag for this project's ticket stub.
  Color getColorTag(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    // Use colorTag from project, or derive from score
    if (colorTag == 'cleared') return colors.cleared;
    if (colorTag == 'hold') return colors.hold;
    if (colorTag == 'rejected') return colors.rejected;
    if (colorTag == 'info') return colors.info;
    return colors.signal;
  }

  /// Get the ticket card color accent.
  Color getTicketAccent(BuildContext context) {
    return getColorTag(context);
  }

  /// String representation for debug.
  @override
  String toString() =>
      'Project{$name, id: ${id.substring(0, 8)}..., colorTag: $colorTag, score: $readinessScore}';
}