import 'package:flutter/material.dart';
import '../theme/submitra_theme.dart';

/// The same dashed line used inside tickets, for separating sections on ink backgrounds.
/// Color: hairline, dashes 6px long, 5px gap, 1.5px thick.
class PerforationDivider extends StatelessWidget {
  final double? thickness; // default 1.5 visual, we use strokeWidth
  final double? spaceAbove;
  final double? spaceBelow;

  const PerforationDivider({
    super.key,
    this.thickness,
    this.spaceAbove,
    this.spaceBelow,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;

    final dashWidth = 6.0;
    final dashGap = 5.0;

    return CustomPaint(
      size: const Size(double.infinity, 3),
      painter: _PerforationPainter(
        color: colors.hairline,
        dashWidth: dashWidth,
        dashGap: dashGap,
      ),
    );
  }
}

/// Painter for perforation dashes.
class _PerforationPainter extends CustomPainter {
  final Color color;
  final double dashWidth;
  final double dashGap;

  _PerforationPainter({
    required this.color,
    required this.dashWidth,
    required this.dashGap,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final endX = size.width;
    double x = 0.0;

    while (x < endX) {
      canvas.drawLine(Offset(x, size.height / 2), Offset(x + dashWidth, size.height / 2), paint);
      x += dashWidth + dashGap;
    }
  }

  @override
  bool shouldRepaint(_PerforationPainter old) => old.color != color || old.dashWidth != dashWidth || old.dashGap != dashGap;
}