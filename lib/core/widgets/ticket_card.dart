import 'package:flutter/material.dart';
import '../theme/submitra_theme.dart';
import '../haptics.dart';

/// A boarding-pass style ticket card with perforation.
class TicketCard extends StatefulWidget {
  final String projectName;
  final int readinessScore;
  final Color colorTag;
  final bool isSelected;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onDuplicate;
  final VoidCallback? onRename;
  final bool canDelete;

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

  double _getNotchPosition(double height) => height * 0.62;

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.of(context).size.width;
    final height = kToolbarHeight * 2.8;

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

    return GestureDetector(
      onTapDown: (_) {
        setState(() => _pressed = true);
        _scaleController.forward();
        HapticSelection();
      },
      onTapUp: (_) {
        setState(() => _pressed = false);
        _scaleController.reverse();
        if (widget.onTap != null) {
          widget.onTap!();
        }
      },
      onTapCancel: () {
        setState(() => _pressed = false);
        _scaleController.reverse();
      },
      onLongPress: () {
        if (widget.onDuplicate != null || widget.onRename != null || (widget.canDelete && widget.onDelete != null)) {
          HapticLight();
        }
      },
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Card(
          elevation: isDark ? 0 : 2,
          color: colors.paper,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: colors.hairline, width: 1),
          ),
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 12.0,
                  right: 12.0,
                  height: _getNotchPosition(height),
                  child: _TicketContent(
                    projectName: widget.projectName,
                    readinessScore: widget.readinessScore,
                    colorTag: widget.colorTag,
                    stampState: stampState,
                  ),
                ),
                Positioned(
                  top: _getNotchPosition(height) - 1.5,
                  left: 6,
                  right: 6,
                  child: CustomPaint(
                    size: Size(width - 12, 3),
                    painter: _PerforationPainter(color: colors.paperMuted),
                  ),
                ),
                Positioned(
                  top: _getNotchPosition(height) + 2,
                  bottom: 0,
                  left: 12.0,
                  right: 12.0,
                  child: _TicketStub(
                    readinessScore: widget.readinessScore,
                    colorTag: widget.colorTag,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PerforationPainter extends CustomPainter {
  final Color color;

  _PerforationPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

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
    final topText = Padding(
      padding: const EdgeInsets.only(top: 14, left: 4, right: 4),
      child: Text(
        projectName,
        style: const TextStyle(
          fontFamily: 'Manrope',
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1A1D21),
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );

    final stamp = Positioned(
      top: 8,
      right: 0,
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
            color: Color(0xFF1A1205),
          ),
        ),
      ),
    );

    return Container(
      constraints: const BoxConstraints(minHeight: 120),
      child: Stack(
        clipBehavior: Clip.none,
        children: [topText, stamp],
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
    final mono = TextStyle(
      fontFamily: 'JetBrainsMono',
      fontSize: 11,
      color: colors.paperMuted,
    );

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
      padding: const EdgeInsets.only(left: 4, right: 4, bottom: 4),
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
    final p = ((score / 100) * 100).roundToDouble();
    return p.ceil().toString();
  }
}
