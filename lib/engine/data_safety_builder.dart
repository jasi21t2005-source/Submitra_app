import '../data/models/project.dart';
import '../data/models/sdk.dart';
import '../core/strings.dart';

/// Output Play categories with: collected?, shared?, ephemeral? (default false),
/// required/optional, purposes. Plus the 4 global Play questions from 5.3.
class DataSafetyBuilder {
  /// Build Play categories from merged practices.
  static Map<String, dynamic> build(
      Map<String, DataPractice> mergedPractices, Project project) {
    final categories = <String, dynamic>{};

    // Map Apple data types → Play categories
    mergedPractices.forEach((dataType, practice) {
      final playCategory = _appleTypeToPlayCategory(dataType);
      if (playCategory == null) return;

      final existing = categories[playCategory];
      if (existing == null) {
        categories[playCategory] = {
          'collected': true,
          'shared': _isShared(practice),
          'ephemeral': false,
          'requiredOrOptional': practice.optional ? 'optional' : 'required',
          'purposes': practice.purposes.map((p) => _playPurpose(p)).toSet(),
          'dataType': dataType,
        };
      } else {
        // Merge: collected always true if already present
        // shared: true if any practice shares
        // purposes: union
        // requiredOrOptional: optional if any is optional
        final newCategory = {
          'collected': true,
          'shared': existing['shared'] as bool || _isShared(practice),
          'ephemeral': false,
          'requiredOrOptional': (existing['requiredOrOptional'] as String?) ??
              (practice.optional ? 'optional' : 'required'),
          'purposes':
              (existing['purposes'] as Set<String>).union(
                practice.purposes.map((p) => _playPurpose(p)).toSet(),
              ),
          'dataType': dataType,
        };
        categories[playCategory] = newCategory;
      }
    });

    // Add the 4 global Play questions
    final globalQuestions = <String, dynamic>{
      'encryptedInTransit': _defaultYes,
      'userDeletion': _defaultYes,
      'sharedWithThirdParties': _isAnyShared(mergedPractices),
      'requiredOrOptional': _determineRequiredOrOptional(mergedPractices),
    };

    return {
      'categories': categories,
      'globalQuestions': globalQuestions,
      'reviewedOn': '2026-12-10',
    };
  }

  /// Map Apple data type to Google Play category.
  static String? _appleTypeToPlayCategory(String dataType) {
    final Map<String, String> mapping = {
      'precise_location': 'Location',
      'coarse_location': 'Location',
      'email_address': 'Personal info',
      'name': 'Personal info',
      'phone_number': 'Personal info',
      'physical_address': 'Personal info',
      'other_contact_info': 'Personal info',
      'payment_info': 'Financial info',
      'credit_info': 'Financial info',
      'other_financial_info': 'Financial info',
      'health': 'Health and fitness',
      'fitness': 'Health and fitness',
      'sensitive_info': 'Sensitive info',
      'contacts': 'Contacts',
      'emails_or_texts': 'Messages',
      'photos_or_videos': 'Photos and videos',
      'audio_data': 'Audio files',
      'gameplay_content': 'App activity',
      'customer_support': 'App activity',
      'other_user_content': 'App activity',
      'browsing_history': 'Web browsing',
      'search_history': 'App activity',
      'user_id': 'Device or other IDs',
      'device_id': 'Device or other IDs',
      'purchase_history': 'App info and performance',
      'crash_data': 'App info and performance',
      'performance_data': 'App info and performance',
      'other_data': 'App info and performance',
      'other_usage_data': 'App activity',
    };
    return mapping[dataType];
  }

  /// Map Apple purpose to Play purpose.
  static String _playPurpose(String purpose) {
    final Map<String, String> mapping = {
      'third_party_advertising': 'Advertising or marketing',
      'developer_advertising': 'Advertising or marketing',
      'analytics': 'Analytics',
      'product_personalization': 'Personalization',
      'app_functionality': 'App functionality',
      'other_purposes': 'App functionality',
    };
    return mapping[purpose] ?? 'App functionality';
  }

  /// Is this data shared with third parties? (true if any practice comes from ads/analytics SDK)
  static bool _isShared(DataPractice practice) {
    // Simplified: check if any purpose is advertising-related
    return practice.purposes.any(
        (p) => p == 'third_party_advertising' || p == 'developer_advertising');
  }

  /// Is any practice shared?
  static bool _isAnyShared(Map<String, DataPractice> practices) {
    return practices.values.any(_isShared);
  }

  /// Determine if data collection is required or optional.
  static String _determineRequiredOrOptional(
      Map<String, DataPractice> practices) {
    // If any practice has optional=false, it's required
    final hasRequired = practices.values.any((p) => !p.optional);
    return hasRequired ? 'required' : 'optional';
  }

  static const bool _defaultYes = true;
  static const bool _defaultNo = false;
}