import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/strings.dart';
import '../../core/widgets/code_block.dart';
import '../../core/widgets/perforation_divider.dart';
import '../../core/theme/submitra_theme.dart';
import 'package:flutter/services.dart' show HapticFeedback;

/// Outputs screen with tabs: App Privacy, Data Safety, Manifest, Policy.
class OutputsScreen extends StatefulWidget {
  const OutputsScreen({super.key});

  @override
  State<OutputsScreen> createState() => _OutputsScreenState;
}

class _OutputsScreenState extends State<OutputsScreen>
    with SingleTickerProviderStateMixin {
  late final PageController _pageController;
  int _currentTab = 0; // 0=App Privacy, 1=Data Safety, 2=Manifest, 3=Policy

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: colors.ink,
        appBar: _buildAppBar(context, colors, isDark),
        body: _buildBody(context, colors, isDark),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context, SubmitraColors colors, bool isDark) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: const Text('Outputs'),
      bottom: _buildTabBar(context, colors, isDark),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        onPressed: () => context.pop(),
      ),
    );
  }

  TabBar _buildTabBar(BuildContext context, SubmitraColors colors, bool isDark) {
    return TabBar(
      indicator: BoxDecoration(
        color: colors.paper,
        borderRadius: BorderRadius.circular(18),
      ),
      labelColor: colors.paperInk,
      unselectedLabelColor: colors.paperMuted,
      tabs: const [
        Tab(text: 'App Privacy'),
        Tab(text: 'Data Safety'),
        Tab(text: 'Manifest'),
        Tab(text: 'Policy'),
      ],
    );
  }

  Widget _buildBody(BuildContext context, SubmitraColors colors, bool isDark) {
    return TabBarView(
      children: [
        _AppPrivacyTab(),
        _DataSafetyTab(),
        _ManifestTab(),
        _PolicyTab(),
      ],
    );
  }
}

/// App Privacy tab - mimics the App Store privacy card.
class _AppPrivacyTab extends StatefulWidget {
  @override
  State<_AppPrivacyTab> createState() => _AppPrivacyTabState;
}

class _AppPrivacyTabState extends State<_AppPrivacyTabState> {
  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Visual preview mimicking App Store privacy card
    final preview = _buildPrivacyPreview(context, colors, isDark);

    // Step-by-step answers
    final steps = _buildSteps(context, colors, isDark);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'App Privacy',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xE8EDF2),
            ),
          ),
          const SizedBox(height: 24),
          // Visual preview
          _PrivacyPreviewCard(
            dataUsedToTrack: 'Device ID, Product Interaction',
            dataLinked: '—',
            dataNotLinked: 'Email Address, Browsing History',
          ),
          const SizedBox(height: 24),
          // Step-by-step answers
          const Text(
            'Step-by-step answers:',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Color(0xE8EDF2),
            ),
          ),
          const SizedBox(height: 12),
          ...steps,
          const Spacer(),
          // Export button
          _ExportButton(),
        ],
      ),
    );
  }

  List<Widget> _buildSteps(BuildContext context, SubmitraColors colors, bool isDark) {
    // Sample steps based on aggregated practices
    return [
      _StepRow(
        step: '1',
        question: 'Do you or your third-party partners collect data?',
        answer: 'Yes',
      ),
      _StepRow(
        step: '2',
        question: 'What data types are collected?',
        answer: 'Device ID, Product Interaction',
      ),
      _StepRow(
        step: '3',
        question: 'Is any data used for tracking?',
        answer: 'No',
      ),
      _StepRow(
        step: '4',
        question: 'Is any data linked to the user?',
        answer: 'No',
      ),
    ];
  }
}

class _StepRow extends StatelessWidget {
  final String step;
  final String question;
  final String answer;

  const _StepRow({
    required this.step,
    required this.question,
    required this.answer,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              step,
              style: TextStyle(
                fontFamily: 'JetBrainsMono',
                fontSize: 11,
                color: colors.signal,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              question,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 13,
                color: colors.textPrimary,
              ),
            ),
          ),
          Text(
            answer,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 13,
              color: colors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PrivacyPreviewCard extends StatelessWidget {
  final String dataUsedToTrack;
  final String dataLinked;
  final String dataNotLinked;

  const _PrivacyPreviewCard({
    required this.dataUsedToTrack,
    required this.dataLinked,
    required this.dataNotLinked,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.hairline),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Data Used to Track You',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colors.signal,
                ),
              ),
              const Spacer(),
              // Indicator dot
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: colors.rejected,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            dataUsedToTrack,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 12,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                'Data Linked to You',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colors.textTertiary,
                ),
              ),
              const Spacer(),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            dataLinked,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 12,
              color: colors.textTertiary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                'Data Not Linked to You',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colors.cleared,
                ),
              ),
              const Spacer(),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: colors.cleared,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            dataNotLinked,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 12,
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExportButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: ElevatedButton.icon(
        onPressed: () {
          // Export privacy data
          HapticFeedback.lightImpact();
        },
        icon: const Icon(Icons.download_rounded),
        label: const Text('Export'),
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.signal,
          foregroundColor: colors.onSignal,
        ),
      ),
    );
  }
}

/// Data Safety tab.
class _DataSafetyTab extends StatefulWidget {
  @override
  State<_DataSafetyTab> createState() => _DataSafetyTabState;
}

class _DataSafetyTabState extends State<_DataSafetyTabState> {
  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Data Safety',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xE8EDF2),
            ),
          ),
          const SizedBox(height: 24),
          // Categories
          const Text(
            'Data collection categories:',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xE8EDF2),
            ),
          ),
          const SizedBox(height: 12),
          _DataSafetyCategoryRow(
            label: 'Location',
            collected: true,
            shared: false,
            purposes: ['Analytics'],
          ),
          const SizedBox(height: 8),
          _DataSafetyCategoryRow(
            label: 'Personal info',
            collected: true,
            shared: true,
            purposes: ['Advertising'],
          ),
          const SizedBox(height: 8),
          _DataSafetyCategoryRow(
            label: 'App activity',
            collected: false,
            shared: false,
            purposes: [],
          ),
          const SizedBox(height: 24),
          // Global questions
          const Text(
            'Global questions:',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xE8EDF2),
            ),
          ),
          const SizedBox(height: 12),
          ..._globalQuestionRow(
            'Is all data encrypted in transit?',
            true,
          ),
          const SizedBox(height: 8),
          _globalQuestionRow(
            'Can users request data deletion?',
            true,
          ),
          const SizedBox(height: 8),
          _globalQuestionRow(
            'Is data shared with third parties?',
            false,
          ),
          const SizedBox(height: 8),
          _globalQuestionRow(
            'Is data collection required or optional?',
            'optional',
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _DataSafetyCategoryRow({
    required String label,
    required bool collected,
    required bool shared,
    required List<String> purposes,
  }) {
    final colors = SubmitraTheme.of(context).colors;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 13,
              color: colors.textPrimary,
            ),
          ),
        ),
        // Collected badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: collected ? colors.cleared.withOpacity(0.16) : colors.surfaceRaised,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: collected ? colors.cleared : colors.hairline),
          ),
          child: Text(
            collected ? 'Collected' : 'Not collected',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: collected ? colors.cleared : colors.textTertiary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Shared badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: shared ? colors.hold.withOpacity(0.16) : Colors.transparent,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: shared ? colors.hold : Colors.transparent),
          ),
          child: Text(
            shared ? 'Shared' : 'Not shared',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: shared ? colors.hold : colors.textTertiary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _globalQuestionRow(String question, dynamic answer) {
    final colors = SubmitraTheme.of(context).colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              question,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 13,
                color: colors.textPrimary,
              ),
            ),
          ),
          // Confirm toggle
          Switch(
            value: _isAnswerYes(answer),
            onChanged: (_) {},
            activeColor: colors.signal,
          ),
        ],
      ),
    );
  }

  bool _isAnswerYes(dynamic answer) {
    if (answer is bool) return answer;
    if (answer is String) return answer.toString().toLowerCase() == 'yes' || answer.toString() == 'true';
    return false;
  }
}

/// Manifest tab.
class _ManifestTab extends StatefulWidget {
  @override
  State<_ManifestTab> createState() => _ManifestTabState;
}

class _ManifestTabState extends State<_ManifestTabState> {
  final _requiredReasonApis = [
    {'key': 'NSPrivacyAccessedAPICategoryFileTimestamp', 'reason': 'C617.1', 'used': true},
    {'key': 'NSPrivacyAccessedAPICategoryUserDefaults', 'reason': 'CA92.1', 'used': false},
  ];

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Manifest',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xE8EDF2),
            ),
          ),
          const SizedBox(height: 24),

          // Required Reason API questions
          const Text(
            'Required Reason APIs:',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xE8EDF2),
            ),
          ),
          const SizedBox(height: 12),
          ..._buildReasonApiRows(context, colors, isDark),

          const SizedBox(height: 24),

          // Code block of PrivacyInfo.xcprivacy
          const Text(
            'PrivacyInfo.xcprivacy:',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xE8EDF2),
            ),
          ),
          const SizedBox(height: 8),
          _CopyableCodeBlock(
            code: _sampleXcprivacy(),
            language: 'xml',
          ),
          const SizedBox(height: 24),

          // Buttons
          _ManifestButtons(),
        ],
      ),
    );
  }

  List<Widget> _buildReasonApiRows(
      BuildContext context, SubmitraColors colors, bool isDark,
      ) {
    return _requiredReasonApis.map((api) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                api['key'] as String,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 13,
                  color: colors.textPrimary,
                ),
              ),
            ),
            // Toggle switch
            Switch(
              value: api['used'] as bool,
              onChanged: (_) => setState(() => {api['used'] = !api['used']}),
              activeColor: colors.signal,
            ),
          ],
        ),
      );
    }).toList();
  }

  String _sampleXcprivacy() {
    return '''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>NSPrivacyTracking</key>
    <true/>
    <key>NSPrivacyTrackingDomains</key>
    <array/>
    <key>NSPrivacyCollectedDataTypes</key>
    <array>
        <dict>
            <key>NSPrivacyCollectedDataTypeEmailAddress</key>
            <string>YES</string>
            <key>NSPrivacyCollectedDataTypeLinked</key>
            <string>NO</string>
            <key>NSPrivacyCollectedDataTypeTracking</key>
            <string>NO</string>
            <key>NSPrivacyCollectedDataTypePurposes</key>
            <array>
                <string>_NSPrivacyCollectedDataTypePurposeAnalytics</string>
            </array>
        </dict>
    </array>
    <key>NSPrivacyAccessedAPITypes</key>
    <array>
        <dict>
            <key>NSPrivacyAccessedAPICategoryFileTimestamp</key>
            <string>C617.1</string>
        </dict>
    </array>
</dict>
</plist>''';
  }
}

class _CopyableCodeBlock extends StatelessWidget {
  final String code;
  final String language;

  const _CopyableCodeBlock({
    required this.code,
    required this.language,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return CodeBlock(
      label: 'PrivacyInfo.xcprivacy',
      code: code,
      onCopy: () {
        // Copy to clipboard
        HapticFeedback.lightImpact();
      },
    );
  }
}

/// Buttons for Manifest tab: Copy, Share file.
class _ManifestButtons extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                HapticFeedback.lightImpact();
              },
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: colors.hairline),
                padding: const EdgeInsets.all(12),
              ),
              child: const Text('Copy'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                // Write temp file and open share sheet
                HapticFeedback.lightImpact();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.signal,
                foregroundColor: colors.onSignal,
                padding: const EdgeInsets.all(12),
              ),
              child: const Text('Share file'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Policy tab.
class _PolicyTab extends StatefulWidget {
  @override
  State<_PolicyTab> createState() => _PolicyTabState;
}

class _PolicyTabState extends State<_PolicyTab> {
  final _contactEmailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Policy',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xE8EDF2),
              ),
            ),
            const SizedBox(height: 24),

            // Contact email field
            TextFormField(
              controller: _contactEmailController,
              decoration: InputDecoration(
                labelText: 'Contact email',
                hintText: 'contact@yourdomain.app',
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
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  if (!value.contains('@')) {
                    return 'Enter a valid email address';
                  }
                }
                return null;
              },
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 13,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 24),

            // Disclaimer banner
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.surfaceRaised,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: colors.hairline),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 16,
                    color: Colors.amber,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '*Template only — not legal advice. Review before publishing.',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 11,
                        color: Colors.amber,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Simple Markdown preview
            const Text(
              'Preview:',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xE8EDF2),
              ),
            ),
            const SizedBox(height: 8),
            _MarkdownPreview(
              text:
                  '# Privacy Policy\n\n'
                  'Submitra collects no data, works fully offline, stores projects only on the device, '
                  'no analytics, no tracking, no third parties.\n\n'
                  '---\n\n'
                  'Last updated: ${DateTime.now().year}',
            ),
            const SizedBox(height: 24),

            // Buttons: Copy, Share .md
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: colors.hairline),
                      padding: const EdgeInsets.all(12),
                    ),
                    child: const Text('Copy'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // Share .md file
                      HapticFeedback.lightImpact();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.signal,
                      foregroundColor: colors.onSignal,
                      padding: const EdgeInsets.all(12),
                    ),
                    child: const Text('Share .md'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MarkdownPreview extends StatelessWidget {
  final String text;

  const _MarkdownPreview({
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    // Simple markdown renderer without a package
    final colors = SubmitraTheme.of(context).colors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.hairline),
      ),
      padding: const EdgeInsets.all(16),
      child: SelectableText(
        text,
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 13,
          color: colors.textPrimary,
          height: 1.5,
        ),
      ),
    );
  }
}