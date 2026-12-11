import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:go_router/go_router.dart';
import 'package:store_readiness_kit/core/theme/submitra_theme.dart';
import 'package:store_readiness_kit/core/widgets/primary_button.dart';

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

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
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
            _PageIndicator(currentPage: _currentPage, totalPages: 3),
            const SizedBox(height: 40),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (int page) {
                  setState(() => _currentPage = page);
                },
                children: [
                  _Page1(onContinue: _onContinue),
                  _Page2(onContinue: _onContinue),
                  _Page3(onContinue: _onContinue),
                ],
              ),
            ),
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
    if (context.mounted) {
      context.go('/home');
    }
  }
}

class _Page1 extends StatelessWidget {
  final VoidCallback onContinue;
  const _Page1({required this.onContinue});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(double.infinity, double.infinity),
      painter: _Page1Painter(),
      child: const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'MY APP → APP STORE',
                style: TextStyle(
                  fontFamily: 'InstrumentSerif',
                  fontSize: 30,
                  fontWeight: FontWeight.w400,
                  letterSpacing: -0.3,
                  color: Color(0xFF1A1D21),
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Ship without the guesswork.',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0,
                  color: Color(0xFF5C6773),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Page2 extends StatelessWidget {
  final VoidCallback onContinue;
  const _Page2({required this.onContinue});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(double.infinity, double.infinity),
      painter: _Page2Painter(),
      child: const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'SDK CHIPPING',
                style: TextStyle(
                  fontFamily: 'InstrumentSerif',
                  fontSize: 30,
                  fontWeight: FontWeight.w400,
                  letterSpacing: -0.3,
                  color: Color(0xFF1A1D21),
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Every third-party SDK brings data practices. We make them visible.',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0,
                  color: Color(0xFF5C6773),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Page3 extends StatelessWidget {
  final VoidCallback onContinue;
  const _Page3({required this.onContinue});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(double.infinity, double.infinity),
      painter: _Page3Painter(),
      child: const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'GET CLEARED',
                style: TextStyle(
                  fontFamily: 'InstrumentSerif',
                  fontSize: 30,
                  fontWeight: FontWeight.w400,
                  letterSpacing: -0.3,
                  color: Color(0xFF1A1D21),
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Get cleared for takeoff.',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0,
                  color: Color(0xFF5C6773),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Page1Painter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFF3EEE3);
    final path = Path();

    final width = size.width;
    final height = size.height * 0.8;
    const double x = 0.0;
    final double y = (size.height - height) / 2;

    path.addRect(Rect.fromLTWH(x, y, width, height));

    final perforationPaint = Paint()
      ..color = const Color(0xFF6B6459)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const double dashWidth = 6.0;
    const double dashGap = 5.0;
    const double startX = 6.0;
    final endX = size.width - 6.0;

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
  bool shouldRepaint(_Page1Painter old) => false;
}

class _Page2Painter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rectHeight = size.height * 0.3;
    final rectWidth = size.width * 0.6;
    final rectX = (size.width - rectWidth) / 2;
    final rectY = size.height * 0.15;

    final stubPaint = Paint()..color = const Color(0xFF1A1D21);
    final stubPath = Path();
    stubPath.addRect(Rect.fromLTWH(rectX, rectY + rectHeight, rectWidth, rectHeight * 0.3));
    canvas.drawPath(stubPath, stubPaint);
  }

  @override
  bool shouldRepaint(_Page2Painter old) => false;
}

class _Page3Painter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFF3EEE3);
    final path = Path();

    final width = size.width;
    final height = size.height * 0.8;
    const double x = 0.0;
    final double y = (size.height - height) / 2;

    path.addRect(Rect.fromLTWH(x, y, width, height));

    final perforationPaint = Paint()
      ..color = const Color(0xFF6B6459)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const double dashWidth = 6.0;
    const double dashGap = 5.0;
    const double startX = 6.0;
    final endX = width - 6.0;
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

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalPages, (index) {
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
