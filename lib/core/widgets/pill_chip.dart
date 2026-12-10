import 'package:flutter/material.dart';
import '../theme/submitra_theme.dart';

/// A PillChip - height 34, radius 10, border hairline.
/// Selected = fill signal @ 16%, border signal, text onSignal.
/// Animated 150ms.
class PillChip extends StatefulWidget {
  final String label;
  final bool selected;
  final VoidCallback? onSelectedChanged;
  final Color? fillColor;
  final Color? borderColor;
  final Color? textColor;

  const PillChip({
    super.key,
    required this.label,
    required this.selected,
    this.onSelectedChanged,
    this.fillColor,
    this.borderColor,
    this.textColor,
  });

  @override
  State<PillChip> createState() => _PillChipState();
}

class _PillChipState extends State<PillChip>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _animCompleted = false;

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
    final selected = widget.selected;
    final fill = widget.fillColor ?? (selected ? colors.signal.withOpacity(0.16) : Colors.transparent);
    final border = widget.borderColor ?? (selected ? colors.signal : colors.hairline);
    final text = widget.textColor ?? (selected ? colors.onSignal : colors.textPrimary);

    // Animation for toggle state change
    if (widget.onSelectedChanged != null && !_animCompleted) {
      _controller.forward().then((_) => _animCompleted = true);
    }

    return AnimatedScale(
      scale: selected && !_animCompleted ? 0.95 : 1.0,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: fill,
          border: Border.all(color: border, width: 1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: TextButton(
          onPressed: () {
            widget.onSelectedChanged?.call();
            // Light haptic
            HapticLight();
          },
          child: Text(
            widget.label,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
              color: text,
            ),
          ),
        ),
      ),
    );
  }
}