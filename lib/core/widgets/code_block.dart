import 'package:flutter/material.dart';
import '../theme/submitra_theme.dart';

/// A code/ text block with background, border, and a "Copy" button.
/// Horizontally scrollable for long lines. Selectable text.
class CodeBlock extends StatefulWidget {
  final String label; // e.g. "PrivacyInfo.xcprivacy"
  final String code; // the code/text to display
  final VoidCallback? onCopy; // called when copy tapped

  const CodeBlock({
    super.key,
    required this.label,
    required this.code,
    this.onCopy,
  });

  @override
  State<CodeBlock> createState() => _CodeBlockState();
}

class _CodeBlockState extends State<CodeBlock>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  bool _isCopied = false;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(vsync: this, duration: const Duration(milliseconds: 120));
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  // Platform channel to copy to clipboard
  // We'll use the share_plus approach or a simple method
  Future<void> _copyToClipboard(BuildContext context) async {
    try {
      await Clipboard.setData(ClipboardData(text: widget.code));
      _isCopied = true;
      _scaleController.forward().then((_) {
        // Auto-reset after 1.5s
        _scaleController.reverse();
        _isCopied = false;
      });
      // Toast "Copied" for 1.5s
      // We'll use a custom toast later
      if (widget.onCopy != null) {
        widget.onCopy!();
      }
    } catch (e) {
      // Show error toast
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final displayLabel = Text(
      widget.label,
      style: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
        color: colors.signal,
      ),
    );

    final codeText = SelectableText(
      widget.code,
      style: TextStyle(
        fontFamily: 'JetBrainsMono',
        fontSize: 12,
        color: colors.textPrimary,
        height: 1.5,
      ),
      scrollable: true,
    );

    final copyButton = TextButton(
      onPressed: () => _copyToClipboard(context),
      child: Text(
        _isCopied ? 'Copied!' : 'Copy',
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: colors.signal,
          letterSpacing: 0.5,
        ),
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.hairline),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              child: DefaultTextStyle(
                style: TextStyle(
                  fontFamily: 'JetBrainsMono',
                  fontSize: 12,
                  color: colors.textPrimary,
                  height: 1.5,
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(width: 8),
                      codeText,
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            copyButton,
          ],
        ),
      ),
    );
  }
}