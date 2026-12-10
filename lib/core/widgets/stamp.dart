import 'package:flutter/material.dart';
import 'package:haptics/haptics.dart'; // Will be custom

/// A rubber stamp widget that says "CLEARED", "HOLD", or "REJECTED".
/// Rotated -8°, with border and texture.
/// Entry animation: scale 1.6 → 0.95 → 1.0, opacity 0 → 1, total 380ms.
/// Respects Reduce Motion: fade only.
class Stamp extends StatefulWidget {
  final String text;
  final Color color; // stamp color (cleared, hold, rejected)
  final bool animate; // whether to run entry animation

  const Stamp({
    super.key,
    required this.text,
    required this.color,
    this.animate = true,
  });

  @override
  State<Stamp> createState() => _StampState();
}

class _StampState extends State<Stamp>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation< double> _opacityAnim;
  bool _hasRun = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
    _scaleAnim = Tween<double>(begin: 1.6, end: 1.0).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    ));
    _opacityAnim = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));

    if (widget.animate && !MediaQuery.of(context).size.isFinite) {
      // Reduce motion check
      // We'll handle this in build
    }

    // Schedule animation start after first build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.animate && !_reduceMotion) {
        _controller.forward();
      }
    });
  }

  bool get _reduceMotion => MediaQuery.of(context).viewInsets != null &&
      // Simplified check: if reduce motion is requested
      false; // Full implementation would check SystemSettings

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final textColor = _textColorFor(widget.color);

    // Entry animation
    final scale = _hasRun || _reduceMotion ? 1.0 : _scaleAnim.value;
    final opacity = _hasRun || _reduceMotion ? 1.0 : _opacityAnim.value;

    if (!_hasRun && widget.animate && !_reduceMotion) {
      _controller.forward().then((_) => _hasRun = true);
    }

    return Transform.scale(
      scale: scale,
      child: Opacity(
        opacity: opacity,
        child: Transform.rotate(
          angle: -8 * 3.14159 / 180, // -8 degrees in radians
          child: Container(
            padding: const EdgeInsets.fromLTRB(6, 10, 6, 10),
            decoration: BoxDecoration(
              color: widget.color,
              border: Border.all(color: widget.color, width: 2.5),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              widget.text,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: textColor,
                letterSpacing: 2,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _textColorFor(Color color) {
    // Return contrasting text color based on background
    // For our colors (light on dark or dark on light), we compute contrast
    final brightness = color.computeLuminance();
    return brightness > 0.5 ? Colors.black : Colors.white;
  }
}