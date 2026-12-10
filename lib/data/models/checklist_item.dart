import '../core/strings.dart';

/// Checklist item with optional section, why text, guideline code, and applicability.
class ChecklistItem {
  final String id;
  final String title;
  final String? section;
  final String? why; // 1-3 sentences
  final String? guideline; // optional guideline code
  final String? appliesIf; // optional trait key, e.g. "hasAccounts"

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
      'ChecklistItem{$id, $title, section: $section, guideline: $guideline, appliesIf: $appliesIf}';
}