import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/sdk.dart';
import 'models/permission_entry.dart';
import 'models/guideline.dart';
import 'models/checklist_item.dart';
import '../core/haptics.dart';

/// Loads catalog JSON assets from the flutter assets folder.
class CatalogLoader {
  final String? _rootAssetPath;

  CatalogLoader([this._rootAssetPath]);

  /// Load sdks.json from assets.
  Future<List<Sdk>> loadSdks() async {
    final data = await rootBundle.loadString('assets/catalog/sdks.json');
    final map = jsonDecode(data) as Map<String, dynamic>;
    final sdkMap = map['sdks'] as List<dynamic>;
    return sdkMap.map((e) => Sdk.fromMap(e as Map<String, dynamic>)).toList();
  }

  /// Load permissions.json from assets.
  Future<List<PermissionEntry>> loadPermissions() async {
    final data = await rootBundle.loadString('assets/catalog/permissions.json');
    final map = jsonDecode(data) as Map<String, dynamic>;
    final sdkMap = map['permissions'] as List<dynamic>;
    return sdkMap.map((e) => PermissionEntry.fromMap(e as Map<String, dynamic>)).toList();
  }

  /// Load guidelines.json from assets.
  Future<List<Guideline>> loadGuidelines() async {
    final data = await rootBundle.loadString('assets/catalog/guidelines.json');
    final map = jsonDecode(data) as Map<String, dynamic>;
    final sdkMap = map['guidelines'] as List<dynamic>;
    return sdkMap.map((e) => Guideline.fromMap(e as Map<String, dynamic>)).toList();
  }

  /// Load iOS checklist from assets.
  Future<List<ChecklistItem>> loadIosChecklist() async {
    final data = await rootBundle.loadString('assets/catalog/checklist_ios.json');
    final map = jsonDecode(data) as Map<String, dynamic>;
    final sdkMap = map['items'] as List<dynamic>;
    return sdkMap.map((e) => ChecklistItem.fromMap(e as Map<String, dynamic>)).toList();
  }

  /// Load Android checklist from assets.
  Future<List<ChecklistItem>> loadAndroidChecklist() async {
    final data = await rootBundle.loadString('assets/catalog/checklist_android.json');
    final map = jsonDecode(data) as Map<String, dynamic>;
    final sdkMap = map['items'] as List<dynamic>;
    return sdkMap.map((e) => ChecklistItem.fromMap(e as Map<String, dynamic>)).toList();
  }

  /// Show a verification note with "Open official disclosure" button functionality.
  void showVerificationNote(BuildContext context, String sdkName, String officialUrl) {
    HapticLight();
  }
}
