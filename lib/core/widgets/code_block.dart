import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/submitra_theme.dart';

/// A code/ text block with background, border, and a "Copy" button.
class CodeBlock extends StatefulWidget {
  final String label;
  final String code;
  final VoidCallback? onCopy;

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

  Future<void> _copyToClipboard(BuildContext context) async {
    try {
      await Clipboard.setData(ClipboardData(text: widget.code));
      setState(() {
        _isCopied = true;
      });
      _scaleController.forward().then((_) {
        _scaleController.reverse();
        setState(() {
          _isCopied = false;
        });
      });
      if (widget.onCopy != null) {
        widget.onCopy!();
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;

    final codeText = SelectableText(
      widget.code,
      style: TextStyle(
        fontFamily: 'JetBrainsMono',
        fontSize: 12,
        color: colors.textPrimary,
        height: 1.5,
      ),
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
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: codeText,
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
