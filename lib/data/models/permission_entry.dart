import '../core/strings.dart';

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