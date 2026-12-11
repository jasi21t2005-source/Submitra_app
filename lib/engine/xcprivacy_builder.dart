import '../data/models/project.dart' hide Sdk;
import '../data/models/sdk.dart';
import 'privacy_aggregator.dart';

/// Generate a valid Apple PrivacyInfo.xcprivacy plist XML string.
class XcprivacyBuilder {
  static String build(Project project, List<Sdk> sdkCatalog) {
    final merged = PrivacyAggregator.merge(project, sdkCatalog);
    final tracking = merged.values.any((p) => p.usedForTracking);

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

    final accessedApis = _buildAccessedApis();

    final buffer = StringBuffer();
    buffer.writeln('<?xml version="1.0" encoding="UTF-8"?>');
    buffer.writeln(
        '<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">');
    buffer.writeln('<plist version="1.0">');
    buffer.writeln('<dict>');

    buffer.writeln('<key>NSPrivacyTracking</key>');
    buffer.writeln(tracking ? '<true/>' : '<false/>');

    buffer.writeln('<key>NSPrivacyTrackingDomains</key>');
    buffer.writeln('<array/>');

    buffer.writeln('<key>NSPrivacyCollectedDataTypes</key>');
    buffer.writeln('<array>');
    for (final dt in dataTypes) {
      buffer.writeln('<dict>');
      dt.forEach((key, value) {
        buffer.writeln('<key>$key</key>');
        if (value is List) {
          buffer.writeln('<array>');
          for (final item in value) {
            buffer.writeln('<string>$item</string>');
          }
          buffer.writeln('</array>');
        } else {
          buffer.writeln('<string>$value</string>');
        }
      });
      buffer.writeln('</dict>');
    }
    buffer.writeln('</array>');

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

  static List<String> _purposesArray(Set<String> purposes) {
    if (purposes.isEmpty) return [];
    return purposes
        .map((p) => '_NSPrivacyCollectedDataTypePurpose${_purposeConstant(p)}')
        .toList();
  }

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

  static List<Map<String, String>> _buildAccessedApis() {
    return [
      {
        'NSPrivacyAccessedAPICategoryFileTimestamp': 'C617.1',
      },
    ];
  }
}
