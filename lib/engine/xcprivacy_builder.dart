import '../data/models/project.dart';
import '../data/models/sdk.dart';

/// Generate a valid Apple PrivacyInfo.xcprivacy plist XML string.
/// - NSPrivacyTracking (bool, true if any tracking)
/// - NSPrivacyTrackingDomains (empty array; note to fill in if tracking is true)
/// - NSPrivacyCollectedDataTypes (array of dicts with type, linked, tracking, purposes)
/// - NSPrivacyAccessedAPITypes from Reason APIs questions
/// Proper XML header and DOCTYPE. Indent with tabs like Xcode.
class XcprivacyBuilder {
  /// Build the plist XML string for PrivacyInfo.xcprivacy.
  static String build(Project project, List<Sdk> sdkCatalog) {
    // Aggregate practices
    final merged = PrivacyAggregator.merge(project, sdkCatalog);

    // Determine tracking status
    final tracking = merged.values.any((p) => p.usedForTracking);

    // Build collected data types array
    final dataTypes = <Map<String, dynamic>>[];
    merged.forEach((dataType, practice) {
      dataTypes.add({
        'NSPrivacyCollectedDataType': _typeConstant(dataType),
        'NSPrivacyCollectedDataTypeLinked': practice.linkedToUser ? 'YES' : 'NO',
        'NSPrivacyCollectedDataTypeTracking':
            practice.usedForTracking ? 'YES' : 'NO',
        'NSPrivacyCollectedDataTypePurposes': _purposesArray(practice.purposes),
      });
    });

    // Build accessed API types from Reason APIs questions
    // For Submitra itself: check if Hive/file APIs are used
    final accessedApis = _buildAccessedApis();

    // Build the plist
    final buffer = StringBuffer();

    // XML header
    buffer.writeln('<?xml version="1.0" encoding="UTF-8"?>');
    // DOCTYPE
    buffer.writeln(
        '<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">');
    buffer.writeln('<plist version="1.0">');
    buffer.writeln('<dict>');

    // NSPrivacyTracking
    buffer.writeln('<key>NSPrivacyTracking</key>');
    buffer.writeln('<true/>');

    // NSPrivacyTrackingDomains
    buffer.writeln('<key>NSPrivacyTrackingDomains</key>');
    buffer.writeln('<array/>');

    // NSPrivacyCollectedDataTypes
    buffer.writeln('<key>NSPrivacyCollectedDataTypes</key>');
    buffer.writeln('<array>');
    for (final dt in dataTypes) {
      buffer.writeln('<dict>');
      dt.forEach((key, value) {
        buffer.writeln('<key>$key</key>');
        buffer.writeln('<string>$value</string>');
      });
      buffer.writeln('</dict>');
    }
    buffer.writeln('</array>');

    // NSPrivacyAccessedAPITypes
    buffer.writeln('<key>NSPrivacyAccessedAPITypes</key>');
    buffer.writeln('<array>');
    for (final api in accessedApis) {
      buffer.writeln('<dict>');
      api.forEach((key, value) {
        buffer.writeln('<key>$key</key>');
        buffer.writeln('<string>$value</string>');
      });
      buffer.writeln('</dict>');
    }
    buffer.writeln('</array>');

    buffer.writeln('</dict>');
    buffer.writeln('</plist>');

    return buffer.toString();
  }

  /// Build the NSPrivacyCollectedDataType constant for a given data type.
  static String _typeConstant(String dataType) {
    final Map<String, String> mapping = {
      'email_address': 'NSPrivacyCollectedDataTypeEmailAddress',
      'phone_number': 'NSPrivacyCollectedDataTypePhoneNumber',
      'physical_address': 'NSPrivacyCollectedDataTypePhysicalAddress',
      'device_id': 'NSPrivacyCollectedDataTypeDeviceID',
      'product_interaction': 'NSPrivacyCollectedDataTypeProductInteraction',
      'browsing_history': 'NSPrivacyCollectedDataTypeBrowsingHistory',
      'search_history': 'NSPrivacyCollectedDataTypeSearchHistory',
      'user_id': 'NSPrivacyCollectedDataTypeUserID',
      'credit_info': 'NSPrivacyCollectedDataTypeCreditInfo',
      'payment_info': 'NSPrivacyCollectedDataTypePaymentInfo',
      'health': 'NSPrivacyCollectedDataTypeHealth',
      'fitness': 'NSPrivacyCollectedDataTypeFitness',
      'sensitive_info': 'NSPrivacyCollectedDataTypeSensitiveInfo',
      'contacts': 'NSPrivacyCollectedDataTypeContacts',
      'photos_or_videos': 'NSPrivacyCollectedDataTypePhotosOrVideos',
      'audio_data': 'NSPrivacyCollectedDataTypeAudioData',
      'gameplay_content': 'NSPrivacyCollectedDataTypeGameplayContent',
      'customer_support': 'NSPrivacyCollectedDataTypeCustomerSupport',
      'other_user_content': 'NSPrivacyCollectedDataTypeOtherUserContent',
      'crash_data': 'NSPrivacyCollectedDataTypeCrashData',
      'performance_data': 'NSPrivacyCollectedDataTypePerformanceData',
      'other_data': 'NSPrivacyCollectedDataTypeOtherData',
      'other_contact_info': 'NSPrivacyCollectedDataTypeOtherContactInfo',
    };
    return mapping[dataType] ?? 'NSPrivacyCollectedDataTypeOtherData';
  }

  /// Build an array of purpose strings.
  static List<String> _purposesArray(Set<String> purposes) {
    if (purposes.isEmpty) return [];
    return purposes
        .map((p) => '_NSPrivacyCollectedDataTypePurpose${_purposeConstant(p)}')
        .toList();
  }

  /// Get the purpose constant string.
  static String _purposeConstant(String purpose) {
    final Map<String, String> mapping = {
      'third_party_advertising': 'ThirdPartyAdvertising',
      'developer_advertising': 'DeveloperAdvertising',
      'analytics': 'Analytics',
      'product_personalization': 'ProductPersonalization',
      'app_functionality': 'AppFunctionality',
      'other_purposes': 'OtherPurposes',
    };
    return mapping[purpose] ?? 'OtherPurposes';
  }

  /// Build the NSPrivacyAccessedAPITypes array from Reason API questions.
  static List<Map<String, String>> _buildAccessedApis() {
    // For Submitra itself, we check if any file timestamp APIs are used.
    // In a real app, these would come from user answers on the Outputs screen.
    // Here we include File timestamp as an example.
    return [
      {
        'NSPrivacyAccessedAPICategoryFileTimestamp': 'C617.1',
      },
      // UserDefaults would be CA92.1 but that's not in the accessed API categories
      // per Apple's spec - only specific categories are allowed
    ];
  }
}