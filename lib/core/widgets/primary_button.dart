import 'package:flutter/material.dart';
import '../theme/submitra_theme.dart';

/// Primary button - height 54, radius 14, fill signal, text onSignal Manrope 700 16.
/// Pressed: darken 8%. Disabled: surfaceRaised + textTertiary.
/// Secondary button: transparent, border hairline, textPrimary.
class PrimaryButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool enabled;
  final bool secondary; // if true, uses secondary style

  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.enabled = true,
    this.secondary = false,
  });

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 150));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final btnHeight = 54.0;
    final radius = 14.0;

    Color _getFillColor() {
      if (!widget.enabled) {
        return colors.surfaceRaised;
      }
      if (widget.secondary) {
        return Colors.transparent;
      }
      // Default: signal fill
      return colors.signal;
    }

    Color _getTextColor() {
      if (!widget.enabled) {
        return colors.textTertiary;
      }
      if (widget.secondary) {
        return colors.textPrimary;
      }
      return colors.onSignal;
    }

    Color _getBorderColor() {
      if (!widget.enabled) {
        return colors.hairline;
      }
      if (widget.secondary) {
        return colors.hairline;
      }
      return colors.signal;
    }

    return GestureDetector(
      onTapDown: (_) {
        if (widget.enabled) {
          _pressed = true;
          _controller.forward();
        }
      },
      onTapUp: (_) {
        if (widget.enabled) {
          _pressed = false;
          _controller.reverse();
        }
      },
      onTapCancel: () {
        if (widget.enabled) {
          _pressed = false;
          _controller.reverse();
        }
      },
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 80),
        curve: Curves.easeOut,
        child: Container(
          height: btnHeight,
          decoration: BoxDecoration(
            color: _getFillColor(),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: _getBorderColor(), width: widget.enabled ? 1.5 : 1),
          ),
          child: Center(
            child: Text(
              widget.text,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _getTextColor(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}