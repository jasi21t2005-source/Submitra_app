import 'dart:math';
import 'package:flutter/material.dart';

import '../../core/strings.dart';
import '../../core/theme/submitra_theme.dart';
import 'data_practice.dart';
import 'permission_entry.dart';
import 'checklist_item.dart';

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
  final rng = Random();
  final uuid = StringBuffer();
  const chars = '0123456789abcdef';
  for (int i = 0; i < 8; i++) {
    uuid.write(chars[rng.nextInt(16)]);
  }
  uuid.write('-');
  for (int i = 0; i < 4; i++) {
    uuid.write(chars[rng.nextInt(16)]);
  }
  uuid.write('-');
  uuid.write('4');
  for (int i = 0; i < 3; i++) {
    uuid.write(chars[rng.nextInt(16)]);
  }
  uuid.write('-');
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
  final Map<String, bool> checklist;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String colorTag;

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

  static String generateId() => _generateId();

  Project copyWith({
    String? id,
    String? name,
    String? bundleId,
    Set<StoreTarget>? stores,
    AppTraits? traits,
    Set<String>? sdkIds,
    List<DataPractice>? ownData,
    List<PermissionEntry>? permissions,
    Map<String, bool>? checklist,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? colorTag,
  }) =>
      Project(
        id: id ?? this.id,
        name: name ?? this.name,
        bundleId: bundleId ?? this.bundleId,
        stores: stores ?? this.stores,
        traits: traits ?? this.traits,
        sdkIds: sdkIds ?? this.sdkIds,
        ownData: ownData ?? this.ownData,
        permissions: permissions ?? this.permissions,
        checklist: checklist ?? this.checklist,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        colorTag: colorTag ?? this.colorTag,
      );

  factory Project.fromMap(Map<String, dynamic> map) => Project(
    id: (map['id']?.toString().isNotEmpty ?? false)
        ? map['id'].toString()
        : _generateId(),
    name: map['name']?.toString() ?? '',
    bundleId: map['bundleId']?.toString(),
    stores: _storeTargetsFromMap(map['stores']),
    traits: map['traits'] is Map
        ? AppTraits.fromMap(Map<String, dynamic>.from(map['traits'] as Map))
        : AppTraits.fromMap(const {}),
    sdkIds: (map['sdkIds'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toSet() ??
        {},
    ownData: (map['ownData'] as List<dynamic>?)
            ?.whereType<Map>()
            .map((e) => DataPractice.fromMap(Map<String, dynamic>.from(e)))
            .toList() ??
        [],
    permissions: (map['permissions'] as List<dynamic>?)
            ?.whereType<Map>()
            .map((e) => PermissionEntry.fromMap(Map<String, dynamic>.from(e)))
            .toList() ??
        [],
    checklist: _checklistFromMap(map['checklist']),
    createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
        DateTime.now(),
    updatedAt: DateTime.tryParse(map['updatedAt']?.toString() ?? '') ??
        DateTime.now(),
    colorTag: map['colorTag']?.toString() ?? 'signal',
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
    'checklist': checklist,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'colorTag': colorTag,
  };

  static Map<String, dynamic> storesToMap(Set<StoreTarget> stores) {
    return {'appStore': stores.contains(StoreTarget.appStore), 'googlePlay': stores.contains(StoreTarget.googlePlay)};
  }

  static Set<StoreTarget> _storeTargetsFromMap(dynamic map) {
    if (map == null) return {};
    final set = <StoreTarget>{};
    if (map is Map) {
      if (map['appStore'] == true) set.add(StoreTarget.appStore);
      if (map['googlePlay'] == true) set.add(StoreTarget.googlePlay);
    }
    return set;
  }

  static Map<String, bool> _checklistFromMap(dynamic map) {
    if (map == null) return {};
    final result = <String, bool>{};
    if (map is Map) {
      map.forEach((k, v) => result[k.toString()] = v == true);
    }
    return result;
  }

  Color getStampColor(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    if (readinessScore >= 85) return colors.cleared;
    if (readinessScore >= 50) return colors.hold;
    return colors.rejected;
  }

  int get readinessScore {
    final totalApplicable = _calculateApplicableChecklistCount();
    final doneApplicable = checklist.values.where((done) => done).length;
    final checklistScore = totalApplicable > 0
        ? (doneApplicable / totalApplicable).clamp(0.0, 1.0) * 40
        : 40;

    final sdkReviewed = sdkIds.isNotEmpty || _isSdkStepReviewed();
    final outputsViewed = _isOutputsViewed();
    final ownDataCompleted = ownData.isNotEmpty;
    final avgQuality = _averagePermissionQuality();

    final sdkScore = sdkReviewed ? 10 : 0;
    final ownDataScore = ownDataCompleted ? 15 : 0;
    final permissionsScore = 20 * (avgQuality / 3);
    final outputsScore = outputsViewed ? 15 : 0;
    final checklistScoreVal = checklistScore;

    return (sdkScore + ownDataScore + permissionsScore + outputsScore + checklistScoreVal).round();
  }

  int _calculateApplicableChecklistCount() {
    var count = 0;
    for (final item in _allChecklistItems()) {
      if (item.appliesIf == null || item.appliesIf == traitsToString()) {
        count++;
      }
    }
    return count;
  }

  List<ChecklistItem> _allChecklistItems() {
    return [];
  }

  bool _isSdkStepReviewed() {
    return sdkIds.isNotEmpty;
  }

  bool _isOutputsViewed() {
    return false;
  }

  double _averagePermissionQuality() {
    if (permissions.isEmpty) return 3.0;
    final total = permissions.map((p) => _qualityString(p.generatedText)).reduce((a, b) => a + b);
    return total / permissions.length;
  }

  int _qualityString(String text) {
    if (text.isEmpty) return 0;
    int score = 0;
    if (text.length >= 40) score++;
    final words = text.split(' ').where((w) => w.length > 3).toSet();
    final stopwords = {
      'the', 'a', 'an', 'and', 'or', 'but', 'is', 'are', 'was', 'were',
      'be', 'been', 'being', 'to', 'of', 'in', 'for', 'on', 'with',
    };
    final meaningful = words.where((w) => !stopwords.contains(w.toLowerCase())).toSet();
    if (meaningful.isNotEmpty) score++;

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
    if (!hasWeakPhrase) score++;
    return score.clamp(0, 3);
  }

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

  Color getQualityColor(BuildContext context, int score) {
    final colors = SubmitraTheme.of(context).colors;
    if (score >= 3) return colors.cleared;
    if (score >= 2) return colors.hold;
    return colors.rejected;
  }

  Color getColorTag(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    if (colorTag == 'cleared') return colors.cleared;
    if (colorTag == 'hold') return colors.hold;
    if (colorTag == 'rejected') return colors.rejected;
    if (colorTag == 'info') return colors.info;
    return colors.signal;
  }

  Color getTicketAccent(BuildContext context) {
    return getColorTag(context);
  }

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

  @override
  String toString() =>
      'Project{$name, id: $id, colorTag: $colorTag, score: $readinessScore}';
}
