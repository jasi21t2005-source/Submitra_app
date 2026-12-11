import 'dart:convert';

import 'package:hive_ce_flutter/hive_flutter.dart';

import '../models/project.dart';

/// Local persistence and JSON import/export repository for projects.
class ProjectRepository {
  ProjectRepository._();

  static final ProjectRepository instance = ProjectRepository._();

  static const String _boxName = 'projects';
  final Map<String, String> _memoryFallback = {};

  Box? get _box => Hive.isBoxOpen(_boxName) ? Hive.box(_boxName) : null;

  List<Project> getAll() {
    final results = <Project>[];
    final box = _box;
    final values = box != null ? box.values : _memoryFallback.values;
    for (final raw in values) {
      try {
        if (raw is String) {
          final decoded = jsonDecode(raw);
          if (decoded is Map) {
            results.add(Project.fromMap(Map<String, dynamic>.from(decoded)));
          }
        } else if (raw is Map) {
          results.add(Project.fromMap(Map<String, dynamic>.from(raw)));
        }
      } catch (_) {
        // Skip malformed entries rather than crashing the list.
      }
    }
    results.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return results;
  }

  Project? getById(String id) {
    for (final project in getAll()) {
      if (project.id == id) return project;
    }
    return null;
  }

  Future<void> save(Project project) async {
    final encoded = jsonEncode(project.toMap());
    final box = _box;
    if (box != null) {
      await box.put(project.id, encoded);
    } else {
      _memoryFallback[project.id] = encoded;
    }
  }

  Future<void> update(String id, Project Function(Project) change) async {
    final current = getById(id);
    if (current == null) throw StateError('Project no longer exists.');
    await save(change(current).copyWith(updatedAt: DateTime.now()));
  }

  Future<void> delete(String id) async {
    final box = _box;
    if (box != null) {
      await box.delete(id);
    } else {
      _memoryFallback.remove(id);
    }
  }

  Future<void> clearAll() async {
    final box = _box;
    if (box != null) {
      await box.clear();
    } else {
      _memoryFallback.clear();
    }
  }

  /// Exports all saved projects as a formatted JSON string.
  String exportAllJson() {
    final projects = getAll();
    final payload = <String, dynamic>{
      'app': 'Submitra',
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'projects': projects.map((p) => p.toMap()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Parses JSON (object with `projects` list, JSON array, or single project object),
  /// validates the entire backup before writing, and returns the number of IDs saved.
  /// Throws [FormatException] with a human-readable message on invalid input.
  Future<int> importFromJson(String rawJson) async {
    final trimmed = rawJson.trim();
    if (trimmed.isEmpty) {
      throw const FormatException('Paste exported JSON before importing.');
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(trimmed);
    } on FormatException {
      throw const FormatException(
        'Invalid JSON format. Check the pasted text.',
      );
    }

    final List<dynamic> rawItems;
    if (decoded is List) {
      rawItems = decoded;
    } else if (decoded is Map) {
      if (decoded.containsKey('projects')) {
        final projects = decoded['projects'];
        if (projects is! List) {
          throw const FormatException('"projects" must be a JSON array.');
        }
        rawItems = projects;
      } else if (decoded.containsKey('name')) {
        rawItems = [decoded];
      } else {
        throw const FormatException(
          'JSON must contain a "projects" array or a project object.',
        );
      }
    } else {
      throw const FormatException('Unsupported JSON structure.');
    }

    if (rawItems.isEmpty) {
      throw const FormatException('No projects found in the JSON.');
    }

    final entries = <String, String>{};
    for (var index = 0; index < rawItems.length; index++) {
      final item = rawItems[index];
      final label = 'Project ${index + 1}';
      if (item is! Map<String, dynamic>) {
        throw FormatException('$label must be a JSON object.');
      }
      final name = item['name'];
      if (name is! String || name.trim().isEmpty) {
        throw FormatException('$label needs a name.');
      }
      // Project.fromMap skips non-object entries when recovering older local data.
      // Reject them in an import so a malformed backup cannot replace valid data.
      for (final field in ['ownData', 'permissions']) {
        final value = item[field];
        if (value != null &&
            (value is! List || value.any((entry) => entry is! Map))) {
          throw FormatException(
            '$label field "$field" must be a list of objects.',
          );
        }
      }
      try {
        final project = Project.fromMap(item);
        entries[project.id] = jsonEncode(project.toMap());
      } on TypeError {
        throw FormatException('$label has invalid project fields.');
      }
    }

    final box = _box;
    if (box != null) {
      await box.putAll(entries);
    } else {
      _memoryFallback.addAll(entries);
    }
    return entries.length;
  }
}
