import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/router.dart';
import '../../core/strings.dart';
import '../../core/theme/submitra_theme.dart';
import '../../core/widgets/code_block.dart';
import '../../core/widgets/primary_button.dart';
import '../../data/catalog_loader.dart';
import '../../data/models/guideline.dart';
import '../../engine/rejection_parser.dart';

/// Matches App Review messages to the bundled guideline catalog.
class RejectionDecoderScreen extends StatefulWidget {
  const RejectionDecoderScreen({super.key});

  @override
  State<RejectionDecoderScreen> createState() => _RejectionDecoderScreenState();
}

class _RejectionDecoderScreenState extends State<RejectionDecoderScreen> {
  final _messageController = TextEditingController();
  List<Guideline>? _catalog;
  List<ParsedResult>? _results;
  bool _isProcessing = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _decode() async {
    final message = _messageController.text.trim();
    if (message.isEmpty || _isProcessing) return;
    FocusScope.of(context).unfocus();
    setState(() => _isProcessing = true);

    try {
      _catalog ??= await CatalogLoader().loadGuidelines();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('The local guideline catalog could not be loaded.'),
        ),
      );
    }

    if (!mounted) return;
    final results = RejectionParser.parse(message, guidelinesCatalog: _catalog);
    setState(() {
      _results = results;
      _isProcessing = false;
    });
    if (results.isNotEmpty) HapticFeedback.selectionClick();
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final results = _results;

    return Scaffold(
      backgroundColor: colors.ink,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(decoderTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => safePop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Paste the message from App Review here:',
                style: TextStyle(color: colors.textSecondary),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _messageController,
                readOnly: _isProcessing,
                minLines: 4,
                maxLines: 8,
                onChanged: (_) => setState(() => _results = null),
                decoration: const InputDecoration(hintText: decoderPlaceholder),
                style: TextStyle(
                  fontFamily: 'JetBrainsMono',
                  fontSize: 13,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                onPressed: _decode,
                enabled:
                    !_isProcessing && _messageController.text.trim().isNotEmpty,
                text: _isProcessing ? 'Decoding…' : 'Decode',
              ),
              if (results != null) ...[
                const SizedBox(height: 24),
                if (results.isEmpty)
                  Text(
                    'No guideline number or matching topic found.',
                    style: TextStyle(color: colors.textSecondary),
                  ),
                for (final result in results)
                  _GuidelineCard(key: ValueKey(result.code), result: result),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _GuidelineCard extends StatelessWidget {
  const _GuidelineCard({super.key, required this.result});

  final ParsedResult result;

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final textTheme = Theme.of(context).textTheme;
    final guideline = result.guideline;
    final label = switch (result.matchType) {
      GuidelineMatch.exact => null,
      GuidelineMatch.parent => 'Related guidance for ${guideline!.code}',
      GuidelineMatch.keyword => 'Possible match by keywords',
      GuidelineMatch.unlisted => 'Guideline details unavailable',
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.hairline),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            result.code,
            style: textTheme.titleLarge?.copyWith(fontFamily: 'JetBrainsMono'),
          ),
          if (label != null) Text(label, style: TextStyle(color: colors.info)),
          const SizedBox(height: 8),
          if (guideline != null) ...[
            Semantics(
              header: true,
              child: Text(guideline.title, style: textTheme.titleMedium),
            ),
            const SizedBox(height: 4),
            Text(guideline.summary),
            if (guideline.commonCauses.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Common causes', style: textTheme.titleSmall),
              for (final cause in guideline.commonCauses) Text('• $cause'),
            ],
            if (guideline.fixSteps.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Suggested steps', style: textTheme.titleSmall),
              for (final (index, step) in guideline.fixSteps.indexed)
                Text('${index + 1}. $step'),
            ],
            if (result.matchType == GuidelineMatch.exact &&
                guideline.replyTemplate.isNotEmpty) ...[
              const SizedBox(height: 12),
              CodeBlock(label: 'Reply template', code: guideline.replyTemplate),
            ],
          ] else
            const Text(
              'Check the review message and Apple’s official guidelines for context.',
            ),
          TextButton(
            onPressed: () => _openGuidelines(context),
            child: const Text('Read Apple’s guidelines'),
          ),
        ],
      ),
    );
  }

  Future<void> _openGuidelines(BuildContext context) async {
    final url = result.guideline?.officialUrl;
    final uri = Uri.parse(
      url == null || url.isEmpty
          ? 'https://developer.apple.com/app-store/review/guidelines/'
          : url,
    );
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // Keep the result visible if the browser is unavailable.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open Apple’s guidelines.')),
    );
  }
}
