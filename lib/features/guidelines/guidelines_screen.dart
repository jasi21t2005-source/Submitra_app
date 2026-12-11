import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/strings.dart';
import '../../core/theme/submitra_theme.dart';
import '../../engine/guideline.dart';
import '../../core/haptics.dart';

/// Guideline Library screen - browse all guidelines.
class GuidelinesScreen extends StatefulWidget {
  const GuidelinesScreen({super.key});

  @override
  State<GuidelinesScreen> createState() => _GuidelinesScreenState();
}

class _GuidelinesScreenState extends State<GuidelinesScreen>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _searchController;
  String _searchQuery = '';
  late final FocusNode _focusNode;
  final bool _hasAppeared = false;

  // Sample guidelines data (normally loaded from guidelines.json)
  final List<Guideline> _allGuidelines = [
    Guideline(
      code: '1.2',
      title: 'Non-exempt encryption',
      summary:
          'Apps that include non-exempt encryption must disclose this in the App Store Connect metadata and provide information about the encryption used.',
      commonCauses: [
        'App includes encryption without proper disclosure',
        'Encryption settings not configured correctly',
      ],
      fixSteps: [
        'Review encryption usage in the app',
        'Add the ITSAppUsesNonExemptEncryption key to Info.plist if needed',
        'Update App Store Connect metadata',
      ],
      replyTemplate:
          'Dear App Review, {appName} has updated its encryption disclosure. The app now properly indicates the use of non-exempt encryption as required.',
      keywords: ['1.2', 'encryption', 'non-exempt', 'ITSAppUsesNonExemptEncryption'],
      officialUrl:
          'https://developer.apple.com/app-store/review/guidelines/',
    ),
    Guideline(
      code: '1.3',
      title: 'Kids category',
      summary:
          'Apps categorized for kids must follow additional rules including COPPA compliance, limited data collection, and no outside links.',
      commonCauses: [
        'App miscategorized as kids-friendly',
        'Data collection exceeds COPPA limits',
        'External links present in kids app',
      ],
      fixSteps: [
        'Re-evaluate if the app should be in the kids category',
        'Limit data collection to COPPA-compliant amounts',
        'Remove or disable external links',
      ],
      replyTemplate:
          'Dear App Review, {appName} has updated its compliance with kids category rules. Data collection is now limited to COPPA requirements.',
      keywords: ['1.3', 'kids', 'COPPA', 'children'],
      officialUrl:
          'https://developer.apple.com/app-store/review/guidelines/',
    ),
    Guideline(
      code: '2.1',
      title: 'Needs review',
      summary:
          'Apps submitted for review must be functionally complete and free of major bugs. The review team must be able to test all features.',
      commonCauses: [
        'App crashes on launch',
        'Major features are broken',
        'Review notes insufficient',
      ],
      fixSteps: [
        'Fix all crashing issues',
        'Ensure all described features work correctly',
        'Provide clear review notes with testing instructions',
      ],
      replyTemplate:
          'Dear App Review, {appName} has been updated to fix the reported issues. All features are now functional and the app launches without crashes.',
      keywords: ['2.1', 'review', 'bugs', 'crashes'],
      officialUrl:
          'https://developer.apple.com/app-store/review/guidelines/',
    ),
    Guideline(
      code: '2.3',
      title: 'App Store small banners',
      summary:
          'Small banners in the app must not contain advertising for other apps or services not related to the app\'s primary function.',
      commonCauses: [
        'Unrelated app advertisements in the app',
        'Banner ads not removed before submission',
      ],
      fixSteps: [
        'Remove all unrelated advertisements',
        'Ensure all banners are relevant to the app\'s function',
        'Review the app experience from the user perspective',
      ],
      replyTemplate:
          'Dear App Review, {appName} has removed the unrelated banner advertisements. The app now contains only relevant content and banners.',
      keywords: ['2.3', 'banner', 'advertisement', 'related'],
      officialUrl:
          'https://developer.apple.com/app-store/review/guidelines/',
    ),
    Guideline(
      code: '2.3.3',
      title: 'App Store review guidelines',
      summary:
          'Apps must follow all published App Store Review Guidelines. Violations can result in rejection or removal from the App Store.',
      commonCauses: [
        'Unknown or misunderstood guideline',
        'Feature that violates a specific rule',
      ],
      fixSteps: [
        'Review the full App Store Review Guidelines',
        'Identify the specific violation',
        'Remove or modify the violating feature',
      ],
      replyTemplate:
          'Dear App Review, {appName} has been updated to comply with the App Store Review Guidelines. The violating feature has been removed or modified.',
      keywords: ['2.3.3', 'guidelines', 'compliance', 'app store'],
      officialUrl:
          'https://developer.apple.com/app-store/review/guidelines/',
    ),
    Guideline(
      code: '2.3.10',
      title: 'Minimum functionality',
      summary:
          'Apps must provide the minimum functionality described in the metadata. Missing required features will result in rejection.',
      commonCauses: [
        'Metadata promises features the app does not have',
        'Required capabilities are disabled',
      ],
      fixSteps: [
        'Update metadata to match actual app functionality',
        'Enable any disabled required capabilities',
        'Test all described features before submission',
      ],
      replyTemplate:
          'Dear App Review, {appName} has updated its metadata to accurately reflect the app\'s functionality. All required features are now present.',
      keywords: ['2.3.10', 'functionality', 'metadata', 'requirements'],
      officialUrl:
          'https://developer.apple.com/app-store/review/guidelines/',
    ),
    Guideline(
      code: '2.5.1',
      title: 'In-app purchases',
      summary:
          'If an app offers in-app purchases, the purchase mechanism must work correctly. Subscriptions must have restore functionality.',
      commonCauses: [
        'Broken purchase flow',
        'Missing restore purchases button',
        'Subscriptions not properly configured',
      ],
      fixSteps: [
        'Test the purchase flow on a real device',
        'Add a Restore Purchases button to the paywall',
        'Configure subscriptions correctly in App Store Connect',
      ],
      replyTemplate:
          'Dear App Review, {appName} has updated the in-app purchase flow. All purchases and restores now work correctly.',
      keywords: ['2.5.1', 'in-app purchase', 'restore', 'subscriptions'],
      officialUrl:
          'https://developer.apple.com/app-store/review/guidelines/',
    ),
    Guideline(
      code: '4.0',
      title: 'Privacy',
      summary:
          'Apps must respect user privacy. The App Privacy nutrition label must accurately reflect the data collected and used.',
      commonCauses: [
        'App Privacy label does not match actual data collection',
        'Missing purpose strings for permissions',
        'Tracking without user consent',
      ],
      fixSteps: [
        'Update the App Privacy label to match actual data collection',
        'Add specific purpose strings for all permissions',
        'Show the ATT prompt before any tracking begins',
      ],
      replyTemplate:
          'Dear App Review, {appName} has updated its App Privacy label. The data collection now accurately reflects the app\'s practices.',
      keywords: ['4.0', 'privacy', 'app privacy', 'tracking'],
      officialUrl:
          'https://developer.apple.com/app-store/review/guidelines/',
    ),
    Guideline(
      code: '4.2',
      title: 'User content',
      summary:
          'Apps that allow users to post content must have mechanisms to report and block inappropriate content.',
      commonCauses: [
        'No report mechanism for user-generated content',
        'No block functionality available',
      ],
      fixSteps: [
        'Add a report button for user-generated content',
        'Add a block user functionality',
        'Implement filtering for inappropriate content',
      ],
      replyTemplate:
          'Dear App Review, {appName} has added report and block capabilities for user-generated content.',
      keywords: ['4.2', 'user content', 'report', 'block'],
      officialUrl:
          'https://developer.apple.com/app-store/review/guidelines/',
    ),
    Guideline(
      code: '4.3',
      title: 'Disallowed content',
      summary:
          'Apps must not contain content that is offensive, mean-spirited, or controversial. This includes pornography, excessive violence, and hate speech.',
      commonCauses: [
        'App contains offensive or controversial content',
        'User-generated content is not moderated',
      ],
      fixSteps: [
        'Review and remove any offensive content',
        'Implement content moderation for user-generated content',
        'Ensure the app is suitable for the target age group',
      ],
      replyTemplate:
          'Dear App Review, {appName} has reviewed and removed the offensive content. The app now complies with content guidelines.',
      keywords: ['4.3', 'content', 'offensive', 'moderation'],
      officialUrl:
          'https://developer.apple.com/app-store/review/guidelines/',
    ),
    Guideline(
      code: '4.8',
      title: 'Third-party login',
      summary:
          'If the app uses third-party login (Google, Facebook, etc.), an equivalent privacy-focused login option must be offered.',
      commonCauses: [
        'Third-party login without alternative options',
        'No privacy-focused login offered',
      ],
      fixSteps: [
        'Add an equivalent privacy-focused login option',
        'Ensure the alternative login respects user privacy',
        'Update the App Privacy label accordingly',
      ],
      replyTemplate:
          'Dear App Review, {appName} has added an equivalent privacy-focused login option. Users can now choose between third-party and privacy-focused authentication.',
      keywords: ['4.8', 'third-party', 'login', 'authentication'],
      officialUrl:
          'https://developer.apple.com/app-store/review/guidelines/',
    ),
    Guideline(
      code: '5.1.1',
      title: 'Review guidelines basic',
      summary:
          'Apps must follow all basic review guidelines. This includes providing accurate metadata, functioning links, and the required features.',
      commonCauses: [
        'Inaccurate app metadata',
        'Broken or missing required capabilities',
        'App name or description does not match the actual app',
      ],
      fixSteps: [
        'Review and correct all app metadata',
        'Ensure all required capabilities are present and enabled',
        'Verify the app name, description, and screenshots are accurate',
      ],
      replyTemplate:
          'Dear App Review, {appName} has updated its metadata and capabilities to comply with the basic review guidelines. All features are now present and functioning.',
      keywords: ['5.1.1', 'basic', 'guidelines', 'metadata', 'capabilities'],
      officialUrl:
          'https://developer.apple.com/app-store/review/guidelines/',
    ),
    Guideline(
      code: '5.1.1(v)',
      title: 'Review guidelines - user input',
      summary:
          'Apps must include user input functionality where required. Demo accounts must be provided for apps with account features.',
      commonCauses: [
        'Missing demo account credentials in Review Notes',
        'Required user input fields not present',
      ],
      fixSteps: [
        'Add demo account credentials to the Review Notes field',
        'Ensure all required user input fields are present and functional',
        'Test the app with the provided demo account',
      ],
      replyTemplate:
          'Dear App Review, {appName} has added the required demo account credentials and user input functionality. The app is now ready for review.',
      keywords: ['5.1.1', 'v', 'user input', 'demo account', 'review notes'],
      officialUrl:
          'https://developer.apple.com/app-store/review/guidelines/',
    ),
    Guideline(
      code: '5.1.2',
      title: 'App integrity',
      summary:
          'Apps must not contain modified or bogus code. The binary submitted must match the submitted build.',
      commonCauses: [
        'App binary does not match the submitted build',
        'Code has been modified after submission',
      ],
      fixSteps: [
        'Rebuild the app from the submitted source code',
        'Ensure the binary matches the App Store Connect build metadata',
        'Do not modify the app after submission until it is reviewed',
      ],
      replyTemplate:
          'Dear App Review, {appName} has been rebuilt from the correct source code. The binary now matches the submitted build.',
      keywords: ['5.1.2', 'integrity', 'binary', 'code'],
      officialUrl:
          'https://developer.apple.com/app-store/review/guidelines/',
    ),
    Guideline(
      code: '5.6',
      title: 'App Privacy',
      summary:
          'The App Privacy nutrition label must be complete and accurate. All collected data types and purposes must be disclosed.',
      commonCauses: [
        'Incomplete App Privacy label',
        'Missing data types in the privacy nutrition label',
        'Tracking disclosed without proper ATT implementation',
      ],
      fixSteps: [
        'Complete the App Privacy nutrition label in App Store Connect',
        'Add all data types that the app collects or uses',
        'Ensure tracking is properly disclosed and ATT is implemented',
      ],
      replyTemplate:
          'Dear App Review, {appName} has completed the App Privacy nutrition label. All data types and purposes are now accurately disclosed.',
      keywords: ['5.6', 'privacy', 'nutrition label', 'tracking', 'data types'],
      officialUrl:
          'https://developer.apple.com/app-store/review/guidelines/',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Filter guidelines based on search query
    final filteredGuidelines = _allGuidelines.where((guideline) {
      final matchesSearch = guideline.title
          .toLowerCase()
          .contains(_searchQuery.toLowerCase()) ||
          guideline.code.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesKeywords = guideline.keywords.any(
          (kw) => kw.toLowerCase().contains(_searchQuery.toLowerCase()));
      return matchesSearch || matchesKeywords;
    }).toList();

    return Scaffold(
      backgroundColor: colors.ink,
      appBar: _buildAppBar(context, colors, isDark),
      body: _buildBody(context, colors, isDark, filteredGuidelines),
    );
  }

  AppBar _buildAppBar(BuildContext context, SubmitraColors colors, bool isDark) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: const Text('Guideline Library'),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        onPressed: () => context.pop(),
      ),
    );
  }

  Widget _buildBody(
      BuildContext context, SubmitraColors colors, bool isDark, List<Guideline> filteredGuidelines) {
    return Column(
      children: [
        // Search field
        Padding(
          padding: const EdgeInsets.all(20),
          child: TextField(
            controller: _searchController,
            focusNode: _focusNode,
            onChanged: (value) {
              setState(() => _searchQuery = value);
            },
            decoration: InputDecoration(
              hintText: 'Search guidelines',
              hintStyle: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 13,
                color: colors.textTertiary,
              ),
              filled: true,
              fillColor: colors.surface,
              border: OutlineInputBorder(
                borderSide: BorderSide(color: colors.hairline),
                borderRadius: BorderRadius.circular(10),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: colors.hairline),
                borderRadius: BorderRadius.circular(10),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: colors.signal, width: 1.5),
                borderRadius: BorderRadius.circular(10),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            ),
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 13,
              color: colors.textPrimary,
            ),
          ),
        ),

        // List of guidelines
        Expanded(
          child: filteredGuidelines.isNotEmpty
              ? _GuidelinesList(
                  guidelines: filteredGuidelines,
                  colors: colors,
                )
              : _EmptyState(
                  colors: colors,
                  onSearch: () {
                    // Clear search or refocus
                  },
                ),
        ),
      ],
    );
  }
}

/// Empty state when no guidelines match search.
class _EmptyState extends StatelessWidget {
  final SubmitraColors colors;
  final VoidCallback? onSearch;

  const _EmptyState({
    required this.colors,
    this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 64,
            color: colors.textTertiary,
          ),
          const SizedBox(height: 16),
          Text(
            'No guidelines found',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 18,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try a different search term',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 14,
              color: colors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

/// List of guidelines.
class _GuidelinesList extends StatelessWidget {
  final List<Guideline> guidelines;
  final SubmitraColors colors;

  const _GuidelinesList({
    required this.guidelines,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(0),
      itemCount: guidelines.length,
      itemBuilder: (context, index) {
        final guideline = guidelines[index];
        return _GuidelineListTile(
          guideline: guideline,
          onTap: () => _onTapGuideline(context, guideline),
        );
      },
    );
  }

  void _onTapGuideline(BuildContext context, Guideline guideline) {
    HapticFeedback.selectionClick();
    // Navigate to detail screen (could use push named route)
    // For now, just show a snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Selected: ${guideline.code} - ${guideline.title}'),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

/// Individual guideline list tile.
class _GuidelineListTile extends StatelessWidget {
  final Guideline guideline;
  final VoidCallback onTap;

  const _GuidelineListTile({
    required this.guideline,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: colors.hairline),
          ),
          child: Row(
            children: [
              // Code pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border.all(color: colors.hairline),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Text(
                  guideline.code,
                  style: TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: colors.signal,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Title
              Expanded(
                child: Text(
                  guideline.title,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 14,
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}