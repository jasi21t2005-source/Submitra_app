import 'package:flutter/material.dart';
import 'package:store_readiness_kit/core/strings.dart';
import 'package:store_readiness_kit/core/theme/submitra_theme.dart';
import 'package:store_readiness_kit/core/widgets/primary_button.dart';
import 'package:flutter/services.dart' show HapticFeedback;

/// Onboarding screen - first launch only, 3 pages.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  late PageController _pageController;
  int _currentPage = 0;
  bool _onboardingDone = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    // Check if onboarding was already done
    _loadOnboardingStatus();
  }

  Future<void> _loadOnboardingStatus() async {
    // In a real app, read from Hive
    // For now, we'll just start onboarding
    // final done = await Hive.box('settings').get('onboardingDone') ?? false;
    // setState(() => _onboardingDone = done);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? colors.ink : colors.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Page indicator
            _PageIndicator(currentPage: _currentPage, totalPages: 3),
            const SizedBox(height: 40),

            // Page content
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (int page) {
                  setState(() => _currentPage = page);
                },
                children: [
                  // Page 1: Boarding-pass ticket sliding in
                  _Page1(
                    onContinue: _onContinue,
                  ),
                  // Page 2: Three SDK chips falling into a ticket
                  _Page2(
                    onContinue: _onContinue,
                  ),
                  // Page 3: Ticket getting stamped "CLEARED"
                  _Page3(
                    onContinue: _onContinue,
                  ),
                ],
              ),
            ),

            // Bottom: PrimaryButton "Continue" / last page "Start a project"
            if (_currentPage < 2)
              Padding(
                padding: const EdgeInsets.all(20),
                child: PrimaryButton(
                  text: 'Continue',
                  onPressed: _onContinue,
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.all(20),
                child: ElevatedButton(
                  onPressed: _onStartProject,
                  child: const Text('Start a project'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _onContinue() {
    HapticFeedback.lightImpact();
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    } else {
      _onStartProject();
    }
  }

  void _onStartProject() {
    HapticFeedback.mediumImpact();
    // Save onboarding done to Hive
    // Navigator.pushReplacementNamed(context, '/home');
    // For now, just go home
    if (context.mounted) {
      context.go('/home');
    }
  }
}

/// Page 1: A boarding-pass ticket sliding in with the title.
class _Page1 extends StatelessWidget {
  final VoidCallback onContinue;
  const _Page1({required this.onContinue});

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Ticket illustration drawn in code (CustomPainter)
    return CustomPaint(
      size: Size(double.infinity, double.infinity),
      painter: _Page1Painter(),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'MY APP → APP STORE',
                style: TextStyle(
                  fontFamily: 'InstrumentSerif',
                  fontSize: 30,
                  fontWeight: FontWeight.w400,
                  letterSpacing: -0.3,
                  color: Color(0x1A1D21),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Ship without the guesswork.',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0,
                  color: Color(0x5C6773),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Page 2: Three SDK chips falling into a ticket, ticket stub showing "DATA: 4 TYPES".
class _Page2 extends StatelessWidget {
  final VoidCallback onContinue;
  const _Page2({required this.onContinue});

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return CustomPaint(
      size: Size(double.infinity, double.infinity),
      painter: _Page2Painter(),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'SDK CHIPPING',
                style: TextStyle(
                  fontFamily: 'InstrumentSerif',
                  fontSize: 30,
                  fontWeight: FontWeight.w400,
                  letterSpacing: -0.3,
                  color: Color(0x1A1D21),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Every third-party SDK brings data practices. We make them visible.',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0,
                  color: Color(0x5C6773),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Page 3: Ticket getting stamped "CLEARED".
class _Page3 extends StatelessWidget {
  final VoidCallback onContinue;
  const _Page3({required this.onContinue});

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return CustomPaint(
      size: Size(double.infinity, double.infinity),
      painter: _Page3Painter(),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'GET CLEARED',
                style: TextStyle(
                  fontFamily: 'InstrumentSerif',
                  fontSize: 30,
                  fontWeight: FontWeight.w400,
                  letterSpacing: -0.3,
                  color: Color(0x1A1D21),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Get cleared for takeoff.',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0,
                  color: Color(0x5C6773),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// CustomPainter for page 1 - boarding pass ticket.
class _Page1Painter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Color(0xF3EEE3);
    final path = Path();

    // Ticket base rectangle
    final width = size.width;
    final height = size.height * 0.8;
    final x = 0;
    final y = (size.height - height) / 2;

    // Main ticket body
    path.addRect(Rect.fromLTWH(x, y, width, height));

    // Two semicircular notches at left and right edges at 62% of height
    final notchRadius = 10.0;
    final notchHeight = height * 0.62;

    // Perforation line at notch height
    final perforationPaint = Paint()
      ..color = Color(0x6B6459)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final dashWidth = 6.0;
    final dashGap = 5.0;
    final startX = 6.0;
    final endX = size.width - 6.0;

    double px = startX;
    while (px < endX) {
      canvas.drawLine(
        Offset(px, y + notchHeight),
        Offset(px + dashWidth, y + notchHeight),
        perforationPaint,
      );
      px += dashWidth + dashGap;
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_Page1Painter old) => false;
}

/// CustomPainter for page 2 - SDK chips falling.
class _Page2Painter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rectHeight = size.height * 0.3;
    final rectWidth = size.width * 0.6;
    final rectX = (size.width - rectWidth) / 2;
    final rectY = size.height * 0.15;

    // Draw a ticket stub at bottom
    final stubPaint = Paint()..color = Color(0x1A1D21);
    final stubPath = Path();
    stubPath.addRect(Rect.fromLTWH(rectX, rectY + rectHeight, rectWidth, rectHeight * 0.3));
    canvas.drawPath(stubPath, stubPaint);

    // Draw data types on stub
    final textStyle = TextStyle(
      fontFamily: 'JetBrainsMono',
      fontSize: 11,
      color: Color(0xFFFFFF),
    );
    final labels = ['DATA', '4', 'TYPES'];
    for (int i = 0; i < labels.length; i++) {
      // Use TextPainter instead of computeRawBox/drawString
      final tp = TextPainter(
        text: TextSpan(text: labels[i], style: textStyle),
        textDirection: TextDirection.ltr,
      );
      tp.layout();
      canvas.drawText(
        labels[i],
        rectX + 10 + (i * (rectWidth / 4)),
        rectY + rectHeight + 20 - tp.height / 2 + tp.height / 2,
      );
      // Draw the baseline-corrected position
      canvas.drawLine(
        Offset(rectX + 10 + (i * (rectWidth / 4)), rectY + rectHeight + 20),
        Offset(rectX + 10 + (i * (rectWidth / 4)) + tp.width, rectY + rectHeight + 20),
        Paint()..color = Colors.red,
      );
    }
  }

  @override
  bool shouldRepaint(_Page2Painter old) => false;
}

/// CustomPainter for page 3 - ticket being stamped.
class _Page3Painter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Draw a ticket shape
    final paint = Paint()..color = Color(0xF3EEE3);
    final path = Path();

    final width = size.width;
    final height = size.height * 0.8;
    final x = 0;
    final y = (size.height - height) / 2;

    // Ticket body
    path.addRect(Rect.fromLTWH(x, y, width, height));

    // Notch cutouts (we'll just draw the rect, the clipping is conceptual)
    // Perforation
    final perforationPaint = Paint()
      ..color = Color(0x6B6459)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final dashWidth = 6.0;
    final dashGap = 5.0;
    final startX = 6.0;
    final endX = x + width - 6.0;
    double px = startX;
    while (px < endX) {
      canvas.drawLine(
        Offset(px, y + height * 0.62),
        Offset(px + dashWidth, y + height * 0.62),
        perforationPaint,
      );
      px += dashWidth + dashGap;
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_Page3Painter old) => false;
}

/// Small page indicator bars.
class _PageIndicator extends StatelessWidget {
  final int currentPage;
  final int totalPages;

  const _PageIndicator({
    required this.currentPage,
    required this.totalPages,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        final isActive = index == currentPage;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 36 : 24,
          height: 4,
          decoration: BoxDecoration(
            color: isActive ? colors.signal : colors.hairline,
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }),
    );
  }
}