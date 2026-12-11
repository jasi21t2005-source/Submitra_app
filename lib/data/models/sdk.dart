import 'data_practice.dart';

/// SDK entry from sdks.json.
class Sdk {
  final String id;
  final String name;
  final String vendor;
  final String category; // analytics, crash, auth, database, messaging, ads, payments, maps
  final String? officialDocs;
  final List<DataPractice> practices;
  final String notes;

  const Sdk({
    required this.id,
    required this.name,
    required this.vendor,
    required this.category,
    this.officialDocs,
    required this.practices,
    required this.notes,
  });

  factory Sdk.fromMap(Map<String, dynamic> map) => Sdk(
    id: map['id'] ?? '',
    name: map['name'] ?? '',
    vendor: map['vendor'] ?? '',
    category: map['category'] ?? '',
    officialDocs: map['officialDocs'],
    practices: (map['practices'] as List<dynamic>?)
        ?.map((e) => DataPractice.fromMap(e as Map<String, dynamic>))
        .toList() ?? [],
    notes: map['notes'] ?? '',
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'vendor': vendor,
    'category': category,
    'officialDocs': officialDocs,
    'practices': practices.map((e) => e.toMap()).toList(),
    'notes': notes,
  };

  @override
  String toString() => 'Sdk{$name, vendor: $vendor, category: $category}';
}
