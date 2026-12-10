import 'package:flutter/material.dart';
import '../theme/submitra_theme.dart';

/// A semicircle readiness gauge (220° sweep) with score animation.
/// Value animates from previous to new over 700ms Curves.easeOutCubic.
/// 30 tick marks around outer edge; center score in monoL; below "READINESS" label.
class ReadinessGauge extends StatefulWidget {
  final int currentScore; // 0-100
  final int targetScore; // new target
  final bool animate; // whether to animate

  const ReadinessGauge({
    super.key,
    required this.currentScore,
    required this.targetScore,
    this.animate = true,
  });

  @override
  State<ReadinessGauge> createState() => _ReadinessGaugeState();
}

class _ReadinessGaugeState extends State<ReadinessGauge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  double _animProgress = 0.0;
  int _resolvedScore = 0;
  bool _hasAnimStarted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _resolvedScore = widget.targetScore;
        _animProgress = 1.0;
        _hasAnimStarted = false;
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ReadinessGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.targetScore != oldWidget.targetScore && !_hasAnimStarted) {
      _hasAnimStarted = true;
      _animProgress = 0.0;
      _resolvedScore = oldWidget.targetScore; // start from old target
      _controller.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Determine threshold color
    Color getThumbColor(int score) {
      if (score >= 85) return colors.cleared;
      if (score >= 50) return colors.hold;
      return colors.rejected;
    }

    final thumbColor = getThumbColor(_resolvedScore);

    // Animate value from previous to new
    if (widget.animate && !_hasAnimStarted) {
      _hasAnimStarted = true;
      _resolvedScore = widget.currentScore;
      _animProgress = 0.0;
      _controller.forward();
    }

    // Interpolated score based on animation progress
    final animatedScore = (lerpDoubleDouble(_resolvedScore, widget.targetScore, _animProgress)).round();

    // Arc sweep: 220 degrees (from -10 to 210 basically)
    final sweep = 220.0; // 220° sweep
    final startAngle = -10.0; // start slightly past 12 o'clock

    return Container(
      width: 220,
      height: 220,
      child: CustomPaint(
        painter: _GaugePainter(
          currentScore: animatedScore,
          maxScore: 100,
          thumbColor: thumbColor,
          colors: colors,
          isDark: isDark,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children [
              Text(
                _formatScore(animatedScore),
                style: const TextStyle(
                  fontFamily: 'JetBrainsMono',
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.5,
                  color: Color(0xE8EDF2),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'READINESS',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.2,
                  color: colors.paperMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double lerpDoubleDouble(int a, int b, double t) => a + (b - a) * t;

  String _formatScore(int score) {
    return score.toString();
  }
}

/// Painter for the semicircle gauge.
class _GaugePainter extends CustomPainter {
  final int currentScore;
  final int maxScore;
  final Color thumbColor;
  final SubmitraColors colors;
  final bool isDark;

  _GaugePainter({
    required this.currentScore,
    required this.maxScore,
    required this.thumbColor,
    required this.colors,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 12;

    // Paint for track (hairline)
    final trackPaint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth: 10
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Paint for track background (light mode: #DDD6C8, dark: #2A323C)
    final trackColor = isDark ? Color(0x2A323C) : Color(0xDDD6C8);
    trackPaint.color = trackColor;
    canvas.drawArc(
      Rect.fromCircle(center: center, width: radius * 2, height: radius * 2),
      -math.pi / 2, // start at 12 o'clock
      220 * 3.14159 / 180, // 220 degrees in radians
      false,
      trackPaint,
    );

    // Value arc - animated sweep based on currentScore / maxScore
    final valuePaint = Paint()
      ..color = thumbColor
      ..strokeWidth: 10
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final valueProgress = currentScore / maxScore;
    final valueSweep = 220 * valueProgress * 3.14159 / 180;

    canvas.drawArc(
      Rect.fromCircle(center: center, width: radius * 2, height: radius * 2),
      -math.pi / 2,
      valueSweep,
      false,
      valuePaint,
    );

    // Tick marks: 30 around outer edge (2px, textTertiary)
    // Every 5th tick longer
    final tickPaint = Paint()
      ..color = colors.textTertiary
      ..strokeWidth: 2
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 30; i++) {
      final angle = -math.pi / 2 + (220 * 3.14159 / 180) * (i / 29);
      final outerRadius = radius + 8;
      final innerRadius = radius - (i % 5 == 0 ? 8 : 2);

      final start = Offset(
        center.dx + outerRadius * math.cos(angle),
        center.dy + outerRadius * math.sin(angle),
      );
      final end = Offset(
        center.dx + innerRadius * math.cos(angle),
        center.dy + innerRadius * math.sin(angle),
      );

      canvas.drawLine(start, end, tickPaint);
    }

    // Center "READINESS" label already built above, just draw score
    // We already draw in the child Center, so nothing extra needed here
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.currentScore != currentScore || old.thumbColor != thumbColor;
}