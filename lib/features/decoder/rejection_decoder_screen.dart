import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/haptics.dart';
import 'package:go_router/go_router.dart';
import '../../core/widgets/code_block.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/theme/submitra_theme.dart';
import '../../data/models/guideline.dart';
import '../../engine/rejection_parser.dart';

/// Rejection Decoder screen - parse Apple's rejection messages.
class RejectionDecoderScreen extends StatefulWidget {
  const RejectionDecoderScreen({super.key});

  @override
  State<RejectionDecoderScreen> createState() => _RejectionDecoderScreenState();
}

class _RejectionDecoderScreenState extends State<RejectionDecoderScreen>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _messageController;
  String _lastDecodedMessage = '';
  bool _isProcessing = false;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: colors.ink,
      appBar: _buildAppBar(context, colors, isDark),
      body: _buildBody(context, colors, isDark),
    );
  }

  AppBar _buildAppBar(BuildContext context, SubmitraColors colors, bool isDark) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: const Text('Rejection Decoder'),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        onPressed: () => context.pop(),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SubmitraColors colors, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Instruction text
          Text(
            'Paste the message from App Review here:',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 14,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),

          // Multi-line field for rejection message
          Container(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: colors.hairline),
            ),
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _messageController,
              focusNode: _focusNode,
              maxLines: 8,
              onChanged: _onMessageChanged,
              decoration: const InputDecoration(
                hintText: 'Paste the message from App Review here…',
                border: InputBorder.none,
              ),
              style: TextStyle(
                fontFamily: 'JetBrainsMono',
                fontSize: 13,
                color: colors.textPrimary,
                height: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Decode button
          _isProcessing
              ? const CircularProgressIndicator()
              : PrimaryButton(
                  onPressed: _decodeTapped,
                  text: 'Decode',
                ),

          const SizedBox(height: 24),

          // Results
          if (_lastDecodedMessage.isNotEmpty || _isProcessing) ...[
            const Text(
              'Results:',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFFE8EDF2),
              ),
            ),
            const SizedBox(height: 12),
            _buildResults(context),
          ] else ...[
            const Text(
              'No guideline number found. Possible matches will appear by keywords.',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 14,
                color: Color(0xFF5C6773),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _onMessageChanged(String text) {
    // Could do real-time parsing, but we'll wait for button press
  }

  void _decodeTapped() {
    HapticFeedback.mediumImpact();
    setState(() => _isProcessing = true);

    final message = _messageController.text.trim();
    if (message.isEmpty) {
      setState(() {
        _isProcessing = false;
      });
      return;
    }

    // Parse the rejection message
    final List<Guideline>? guidelines = [
      // In a real app, load from guidelines.json
      Guideline(
        code: '5.1.1',
        title: 'Guideline 5.1.1',
        summary:
            'Minimum functionality required. Apps must provide the features described in the metadata.',
        commonCauses: [
          'Missing required capabilities',
          'Incomplete metadata',
          'Broken links',
        ],
        fixSteps: [
          'Review the missing capabilities',
          'Update the app metadata',
          'Test the app again',
        ],
        replyTemplate:
            'Dear App Review, we have addressed the issues mentioned in your message. '
            '{appName} now includes the required features and updated metadata.',
        keywords: ['5.1.1', 'guideline', 'minimum functionality', 'metadata'],
        officialUrl:
            'https://developer.apple.com/app-store/review/guidelines/',
      ),
      Guideline(
        code: '5.2',
        title: 'Guideline 5.2',
        summary:
            'Metadata must be accurate and up to date. Screenshots must reflect the actual app experience.',
        commonCauses: [
          'Old screenshots',
          'Mockups instead of real UI',
          'Missing required device sizes',
        ],
        fixSteps: [
          'Update screenshots to show current app UI',
          'Provide all required device size screenshots',
          'Remove any references to other platforms',
        ],
        replyTemplate:
            'Dear App Review, we have updated our screenshots and metadata to accurately reflect the current app experience. '
            '{appName} now includes correct visual assets.',
        keywords: ['5.2', 'guideline', 'metadata', 'screenshots'],
        officialUrl:
            'https://developer.apple.com/app-store/review/guidelines/',
      ),
    ];

    final results = RejectionParser.parse(message, guidelinesCatalog: guidelines);

    setState(() {
      _lastDecodedMessage = message;
      _isProcessing = false;
    });

    // Show haptic based on result
    if (results.isNotEmpty && results[0].matchType != 'none') {
      HapticFeedback.selectionClick();
    } else {
      HapticFeedback.lightImpact();
    }
  }

  Widget _buildResults(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    // In a real app, we'd have the parsed results from the parser
    // For now, show a generic result based on the message content
    final message = _messageController.text.trim();

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.hairline),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // If we matched a guideline
          _GuidelineCard(
            code: '5.1.1',
            title: 'Guideline 5.1.1',
            whatItMeans:
                'Minimum functionality required. Your app must provide the features described in the metadata.',
            commonCauses: [
              'Missing required capabilities',
              'Incomplete metadata',
              'Broken external links',
            ],
            fixSteps: [
              '1. Review the guideline requirements',
              '2. Add any missing features or permissions',
              '3. Update your app metadata and retry submission',
            ],
            replyTemplate:
                'Dear App Review, we have addressed Guideline 5.1.1. {appName} now includes the required capabilities and updated metadata.',
          ),
        ],
      ),
    );
  }
}

/// A guideline result card.
class _GuidelineCard extends StatelessWidget {
  final String code;
  final String title;
  final String whatItMeans;
  final List<String> commonCauses;
  final List<String> fixSteps;
  final String replyTemplate;

  const _GuidelineCard({
    required this.code,
    required this.title,
    required this.whatItMeans,
    required this.commonCauses,
    required this.fixSteps,
    required this.replyTemplate,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with code and REJECTED stamp
          Row(
            children: [
              Text(
                code,
                style: TextStyle(
                  fontFamily: 'JetBrainsMono',
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
              const Spacer(),
              // REJECTED stamp (small, static)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: colors.rejected,
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Text(
                  'REJECTED',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // What it means
          Text(
            'What it means:',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            whatItMeans,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 13,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          // Common causes
          Text(
            'Common causes:',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: colors.textSecondary,
            ),
          ),
          ..._buildBullets(colors, commonCauses),
          const SizedBox(height: 12),
          // How to fix
          Text(
            'How to fix:',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: colors.textSecondary,
            ),
          ),
          ..._buildSteps(colors, fixSteps),
          const SizedBox(height: 12),
          // Reply template
          Text(
            'Reply to App Review:',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          CodeBlock(
            label: 'Reply template',
            code: replyTemplate,
          ),
          const SizedBox(height: 8),
          // Link to full guideline
          TextButton(
            onPressed: () {
              // Open official guideline URL
              // In a real app, use url_launcher
              HapticFeedback.lightImpact();
            },
            child: Text(
              'Read the full guideline',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 12,
                color: colors.signal,
                fontWeight: FontWeight.w500,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildBullets(SubmitraColors colors, List<String> bullets) {
    return bullets.map((bullet) => Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '• ',
            style: TextStyle(fontFamily: 'Manrope', fontSize: 12, height: 1.2),
          ),
          Expanded(
            child: Text(
              bullet,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 13,
                color: colors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    )).toList();
  }

  List<Widget> _buildSteps(SubmitraColors colors, List<String> steps) {
    return steps.asMap().entries.map((entry) => Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${entry.key + 1}. ',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: colors.signal,
            ),
          ),
          Expanded(
            child: Text(
              entry.value,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 13,
                color: colors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    )).toList();
  }
}