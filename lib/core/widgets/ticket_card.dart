import 'package:flutter/material.dart';
import 'package:hive_ce/hive_ce.dart';
import '../theme/submitra_theme.dart';

/// A boarding-pass style ticket card with two semicircular notches and perforation.
/// Used to represent projects on the Home screen.
class TicketCard extends StatefulWidget {
  final String projectName;
  final int readinessScore; // 0 = draft, >=85 cleared, 50-84 hold, <50 rejected
  final Color colorTag; // accent color for stub
  final bool isSelected; // for long-press selection
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onDuplicate;
  final VoidCallback? onRename;
  final bool canDelete; // whether delete is enabled

  const TicketCard({
    super.key,
    required this.projectName,
    required this.readinessScore,
    required this.colorTag,
    this.isSelected = false,
    this.onTap,
    this.onDelete,
    this.onDuplicate,
    this.onRename,
    this.canDelete = true,
  });

  @override
  State<TicketCard> createState() => _TicketCardState();
}

class _TicketCardState extends State<TicketCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  double _getNotchRadius() => 10.0;
  double _getNotchPosition(double height) => height * 0.62;

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.of(context).size.width;
    final height = kToolbarHeight * 2.8; // approx ticket height

    // Determine stamp state
    String stampState;
    if (widget.readinessScore >= 85) {
      stampState = 'CLEARED';
    } else if (widget.readinessScore >= 50) {
      stampState = 'HOLD';
    } else if (widget.readinessScore > 0) {
      stampState = 'REJECTED';
    } else {
      stampState = 'DRAFT';
    }

    // Scale animation on press
    if (_pressed) {
      _scaleController.forward();
    } else {
      _scaleController.stop();
      _scaleController.reset();
    }

    return GestureDetector(
      onTapDown: (_) {
        _pressed = true;
        _scaleController.forward();
        // Light haptic
        HapticSelectionListener(); // will use the haptics.dart later
      },
      onTapUp: (_) {
        _pressed = false;
        _scaleController.reverse();
        if (widget.onTap != null) {
          widget.onTap!();
        }
      },
      onTapCancel: () {
        _pressed = false;
        _scaleController.reverse();
      },
      onLongPress: () {
        // Trigger selection mode
        if (widget.onDuplicate != null || widget.onRename != null || widget.canDelete && widget.onDelete != null) {
          // Light haptic for toggle
          HapticLight(); // placeholder
        }
      },
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Card(
          elevation: isDark ? 0 : 2,
          color: colors.paper,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: colors.hairline, width: 1),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // --- Perforation line across at notch height ---
              Positioned(
                top: _getNotchPosition(height) - 0.75,
                left: 6,
                right: 6,
                child: CustomPaint(
                  size: Size(width - 12, 3),
                  painter: _PerforationPainter(color: colors.paperMuted),
                ),
              ),

              // --- Semicircular notches cut into left and right edges ---
              // Left notch cutout
              Positioned(
                top: 0,
                left: 0,
                width: _getNotchRadius() * 2,
                height: _getNotchPosition(height) * 2,
                child: CustomClipper<Path>(
                  _NotchPath(_getNotchRadius(), isLeft: true),
                ),
              ),
              // Right notch cutout
              Positioned(
                top: 0,
                right: 0,
                width: _getNotchRadius() * 2,
                height: _getNotchPosition(height) * 2,
                child: CustomClipper<Path>(
                  _NotchPath(_getNotchRadius(), isLeft: false),
                ),
              ),

              // --- Card content area (top part) ---
              Positioned(
                top: 0,
                left: _getNotchRadius() * 2,
                right: _getNotchRadius() * 2,
                bottom: _getNotchPosition(height),
                child: _TicketContent(
                  projectName: widget.projectName,
                  readinessScore: widget.readinessScore,
                  colorTag: widget.colorTag,
                  stampState: stampState,
                ),
              ),

              // --- Bottom "stub" ---
              Positioned(
                bottom: 0,
                left: _getNotchRadius() * 2,
                right: _getNotchRadius() * 2,
                child: _TicketStub(
                  readinessScore: widget.readinessScore,
                  colorTag: widget.colorTag,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom clipping path for the semicircular notches.
class _NotchPath extends CustomClipper<Path> {
  final double radius;
  final bool isLeft;

  _NotchPath(this.radius, {required this.isLeft});

  @override
  Path getClip(Size size) {
    final height = size.height;
    final width = size.width;
    final r = radius;

    final path = Path();
    if (isLeft) {
      // Left semicircular notch
      path.addArc(
        Rect.fromLTWH(0, 0, r * 2, r * 2),
        180, // start at right side of arc
        180, // sweep 180 degrees
      );
    } else {
      // Right semicircular notch
      path.addArc(
        Rect.fromLTWH(width - r * 2, 0, r * 2, r * 2),
        0, // start at left side of arc
        180,
      );
    }
    return path;
  }

  @override
  bool shouldReclip(covariant _NotchPath old) => old.radius != radius || old.isLeft != isLeft;
}

/// Painter for the perforation dashed line.
class _PerforationPainter extends CustomPainter {
  final Color color;

  _PerforationPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Dash: 6px long, 5px gap
    final dashWidth = 11.0;
    final dashGap = 5.0;
    final startX = 0.0;
    final endX = size.width;

    double x = startX;
    while (x < endX) {
      canvas.drawLine(Offset(x, size.height / 2), Offset(x + dashWidth, size.height / 2), paint);
      x += dashWidth + dashGap;
    }
  }

  @override
  bool shouldRepaint(_PerforationPainter old) => old.color != color;
}

/// Content area of the ticket (top part).
class _TicketContent extends StatelessWidget {
  final String projectName;
  final int readinessScore;
  final Color colorTag;
  final String stampState;

  const _TicketContent({
    required this.projectName,
    required this.readinessScore,
    required this.colorTag,
    required this.stampState,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    // Top text: project name
    final topText = Padding(
      padding: const EdgeInsets.only(top: 14, left: 12, right: 12),
      child: Text(
        projectName,
        style: const TextStyle(
          fontFamily: 'Manrope',
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: Color(0x1A1D21),
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );

    // Stub accent color bar
    final accent = Container(
      height: 2,
      color: colorTag == Colors.transparent ? colors.signal : colorTag,
    );

    // Stamp in top-right (small)
    final stamp = Positioned(
      top: 8,
      right: 8,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: _stampColor(context, stampState),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          stampState,
          style: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Color(0x1A1205),
          ),
        ),
      ),
    );

    return Container(
      constraints: const BoxConstraints(minHeight: 120),
      child: Stack(
        clipBehavior: Clip.none,
        children: [topText, accent, stamp],
      ),
    );
  }

  Color _stampColor(BuildContext context, String state) {
    switch (state) {
      case 'CLEARED':
        return SubmitraColors.dark().cleared;
      case 'HOLD':
        return SubmitraColors.dark().hold;
      case 'REJECTED':
        return SubmitraColors.dark().rejected;
      default:
        return Colors.transparent;
    }
  }
}

/// Bottom "stub" row of the ticket card.
class _TicketStub extends StatelessWidget {
  final int readinessScore;
  final Color colorTag;

  const _TicketStub({
    required this.readinessScore,
    required this.colorTag,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    // Meta row: READINESS XX% · SDKs N · UPDATED X AGO
    final mono = TextStyle(
      fontFamily: 'JetBrainsMono',
      fontSize: 11,
      color: colors.paperMuted,
    );

    // Color bar (4px wide) using colorTag
    final colorBar = Container(
      width: 4,
      color: colorTag == Colors.transparent ? colors.signal : colorTag,
    );

    final scoreText = readinessScore > 0
        ? 'READINESS ${_readinessPct(readinessScore)}%'
        : 'READINESS 0%';

    return Container(
      color: colors.paper,
      height: 30,
      padding: const EdgeInsets.only(left: 12, right: 12, bottom: 4),
      child: Row(
        children: [
          colorBar,
          const SizedBox(width: 6),
          Text(
            scoreText,
            style: mono.copyWith(color: colors.paperInk),
          ),
          const Spacer(),
          Text(
            'SDKs 0',
            style: mono.copyWith(color: colors.paperMuted),
          ),
          const SizedBox(width: 8),
          Text(
            'UPDATED --',
            style: mono.copyWith(color: colors.paperMuted),
          ),
        ],
      ),
    );
  }

  String _readinessPct(int score) {
    // Map score 0-100 to a rounded percentage
    final p = ((score / 100) * 100).roundToDouble();
    return p.ceil().toString();
  }
}