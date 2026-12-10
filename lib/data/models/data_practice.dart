import '../core/strings.dart';

/// A data practice representing what data is collected and why.
/// Either from an SDK or the developer's own code.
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

  /// Get display name for the data type (localized/nice formatting).
  String getDisplayName() {
    final Map<String, String> typeNames = {
      'email_address': 'Email Address',
      'phone_number': 'Phone Number',
      'physical_address': 'Physical Address',
      'device_id': 'Device ID',
      'product_interaction': 'Product Interaction',
      'browsing_history': 'Browsing History',
      'search_history': 'Search History',
      'user_id': 'User ID',
      'credit_info': 'Credit Info',
      'payment_info': 'Payment Info',
      'health': 'Health',
      'fitness': 'Fitness',
      'sensitive_info': 'Sensitive Info',
      'other_data': 'Other Data',
      'contacts': 'Contacts',
      'photos_or_videos': 'Photos or Videos',
      'audio_data': 'Audio Data',
      'gameplay_content': 'Gameplay Content',
      'customer_support': 'Customer Support',
      'other_user_content': 'Other User Content',
      'crash_data': 'Crash Data',
      'performance_data': 'Performance Data',
    };
    return typeNames[dataType] ?? dataType;
  }

  /// Get purpose display name.
  String getPurposeDisplayName(BuildContext context, String purpose) {
    final Map<String, String> purposeNames = {
      'third_party_advertising': 'Third-party advertising',
      'developer_advertising': 'Developer advertising',
      'analytics': 'Analytics',
      'product_personalization': 'Product personalization',
      'app_functionality': 'App functionality',
      'other_purposes': 'Other purposes',
    };
    return purposeNames[purpose] ?? purpose;
  }

  /// Merge rule: same dataType → union of purposes, linked = any, tracking = any, optional = all.
  static DataPractice merge(List<DataPractice> practices) {
    if (practices.isEmpty) return DataPractice(
      dataType: '',
      purposes: {},
      linkedToUser: false,
      usedForTracking: false,
      optional: true,
      source: '',
    );

    final first = practices.first;
    final mergedPurposes = <String>{};
    final linkedOr = <bool>[];
    final trackedOr = <bool>[];
    final optionalAnd = true;

    for (final p in practices) {
      mergedPurposes.addAll(p.purposes);
      linkedOr.add(p.linkedToUser);
      trackedOr.add(p.usedForTracking);
      optionalAnd = optionalAnd && p.optional;
    }

    return DataPractice(
      dataType: first.dataType,
      purposes: mergedPurposes,
      linkedToUser: linkedOr.contains(true),
      usedForTracking: trackedOr.contains(true),
      optional: optionalAnd,
      source: 'merged',
    );
  }

  /// Get display name for the data type.
  String getDisplayName(BuildContext context) {
    return DataPracticeTypeLookup.lookup(dataType);
  }
}

/// Lookup table for data type display names.
class DataPracticeTypeLookup {
  static final Map<String, String> _map = {
    'email_address': 'Email Address',
    'phone_number': 'Phone Number',
    'physical_address': 'Physical Address',
    'device_id': 'Device ID',
    'product_interaction': 'Product Interaction',
    'browsing_history': 'Browsing History',
    'search_history': 'Search History',
    'user_id': 'User ID',
    'credit_info': 'Credit Info',
    'payment_info': 'Payment Info',
    'health': 'Health',
    'fitness': 'Fitness',
    'sensitive_info': 'Sensitive Info',
    'other_data': 'Other Data',
    'contacts': 'Contacts',
    'photos_or_videos': 'Photos or Videos',
    'audio_data': 'Audio Data',
    'gameplay_content': 'Gameplay Content',
    'customer_support': 'Customer Support',
    'other_user_content': 'Other User Content',
    'crash_data': 'Crash Data',
    'performance_data': 'Performance Data',
    'other_contact_info': 'Other Contact Info',
  };

  static String lookup(String dataType) => _map[dataType] ?? dataType;
}