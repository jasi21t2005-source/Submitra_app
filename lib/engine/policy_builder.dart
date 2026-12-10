import '../data/models/project.dart';
import '../core/strings.dart';

/// Markdown privacy policy with sections: Overview, Data We Collect,
/// Third-Party Services, How We Use Data, Data Retention,
/// Your Rights & Deletion, Children (if forKids), Contact ({contactEmail} placeholder),
/// Last updated date.
/// If nothing collected, produce the short "We do not collect any personal data" version.
/// Show a banner on screen: "Template only — not legal advice. Review before publishing."
class PolicyBuilder {
  /// Build a markdown privacy policy string from a project.
  static String build(Project project) {
    final hasData = project.ownData.isNotEmpty;
    final hasThirdParty = project.sdkIds.isNotEmpty;
    final contactEmail = '{CONTACT_EMAIL}'; // placeholder

    if (!hasData && !hasThirdParty) {
      return '''We do not collect any personal data.

Last updated: ${DateTime.now().toLocal().toString().split(' ')[0]}
''';
    }

    final lines = <String>[];

    // Header
    lines.add('# Privacy Policy');
    lines.add('');
    lines.add('**Submitra**');
    lines.add('');

    // Overview
    lines.add('## Overview');
    lines.add(
        'Submitra is a tool that helps mobile developers prepare their apps for '
        'App Store and Google Play submission. This privacy policy explains '
        'what data the app collects and how it is used.');
    lines.add('');

    // Data We Collect
    lines.add('## Data We Collect');
    if (hasData) {
      lines.add('### Your Code Collections');
      _addDataSections(lines, project.ownData);
    } else {
      lines.add('_No personal data collected from your own code._');
    }
    lines.add('');

    // Third-Party Services
    lines.add('## Third-Party Services');
    if (hasThirdParty) {
      lines.add('Submitra integrates with the following third-party SDKs:');
      for (final sdkId in project.sdkIds) {
        final sdkName = _sdkNameFromId(sdkId);
        lines.add('- $sdkName');
      }
    } else {
      lines.add('_No third-party SDKs integrated._');
    }
    lines.add('');

    // How We Use Data
    lines.add('## How We Use Data');
    if (hasData) {
      lines.add('Submitra uses the collected data types to generate '
          'accurate privacy labels for your app submission.');
    }
    if (hasThirdParty) {
      lines.add('Third-party SDKs may collect data as described by their '
          'respective privacy policies.');
    }
    lines.add('');

    // Data Retention
    lines.add('## Data Retention');
    lines.add(
        'Submitra stores all project data locally on your device. No data is '
        'transmitted to any server or third party. You can export or delete '
        'your data at any time.');
    lines.add('');

    // Your Rights & Deletion
    lines.add('## Your Rights & Deletion');
    lines.add(
        'You can request deletion of your project data at any time. '
        'Exported data files can be deleted from your device.');
    lines.add('');

    // Children
    if (project.traits.forKids) {
      lines.add('## Children');
      lines.add(
          'This app is not directed to children under 13 and does not knowingly '
          'collect personal data from children.');
      lines.add('');
    }

    // Contact
    lines.add('## Contact');
    lines.add(
        'If you have questions or requests regarding this privacy policy, '
        'please contact us at $contactEmail.');
    lines.add('');

    // Last updated
    lines.add('---');
    lines.add(
        'Last updated: ${DateTime.now().toLocal().toString().split(' ')[0]}');

    return lines.join('\n');
  }

  /// Add data type sections.
  static void _addDataSections(List<String> lines, List<DataPractice> practices) {
    // Group by data type
    final grouped = <String, List<DataPractice>>{};
    for (final p in practices) {
      if (grouped[p.dataType] == null) {
        grouped[p.dataType] = [];
      }
      grouped[p.dataType]!.add(p);
    }

    // Sort by data type order
    final typeOrder = [
      'email_address', 'phone_number', 'physical_address', 'device_id',
      'product_interaction', 'browsing_history', 'search_history',
      'user_id', 'credit_info', 'payment_info', 'health', 'fitness',
      'sensitive_info', 'contacts', 'photos_or_videos', 'audio_data'
    ];

    for (final type in typeOrder) {
      final ps = grouped[type];
      if (ps != null && ps.isNotEmpty) {
        lines.add('### ${_dataTypeDisplayName(type)}');
        for (final p in ps) {
          final purposes = p.purposes.join(', ');
          final linked = p.linkedToUser ? 'linked to user' : 'not linked to user';
          final tracking = p.usedForTracking ? 'used for tracking' : 'not used for tracking';
          final optional = p.optional ? 'optional' : 'required';
          lines.add('- $purposes — $linked, $tracking, $optional');
        }
      }
    }
  }

  /// Get display name for data type.
  static String _dataTypeDisplayName(String type) {
    final Map<String, String> names = {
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
      'contacts': 'Contacts',
      'photos_or_videos': 'Photos or Videos',
      'audio_data': 'Audio Data',
    };
    return names[type] ?? type;
  }

  /// Get vendor name from SDK ID.
  static String _sdkNameFromId(String sdkId) {
    final Map<String, String> names = {
      'firebase_analytics': 'Firebase Analytics',
      'firebase_crashlytics': 'Firebase Crashlytics',
      'firebase_auth': 'Firebase Auth',
      'cloud_firestore': 'Cloud Firestore',
      'firebase_messaging': 'Firebase Cloud Messaging',
      'google_admob': 'Google AdMob',
      'google_sign_in': 'Google Sign-In',
      'facebook_login': 'Facebook Login',
      'meta_audience_network': 'Meta Audience Network',
      'revenuecat': 'RevenueCat',
      'onesignal': 'OneSignal',
      'supabase': 'Supabase',
      'sentry': 'Sentry',
      'mixpanel': 'Mixpanel',
      'amplitude': 'Amplitude',
      'stripe': 'Stripe',
      'google_maps': 'Google Maps',
    };
    return names[sdkId] ?? sdkId;
  }
}