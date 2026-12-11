import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:go_router/go_router.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:store_readiness_kit/core/strings.dart';
import 'package:store_readiness_kit/core/theme/submitra_theme.dart';
import 'package:store_readiness_kit/core/widgets/primary_button.dart';

/// Onboarding screen - first launch only, 3 consistent boarding-pass pages.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _pageController;
  int _currentPage = 0;

  static const _pages = [
    _OnboardingPageData(
      passNumber: 'PASS 01 / 03',
      statusBadge: 'PRE-FLIGHT',
      icon: Icons.flight_takeoff_rounded,
      kicker: onboardingPage1Title,
      headline: onboardingPage1Headline,
      body: onboardingPage1Body,
      stubLeftLabel: 'ROUTE',
      stubLeftValue: 'IOS · PLAY',
      stubRightLabel: 'CHECK',
      stubRightValue: 'PAPERWORK',
    ),
    _OnboardingPageData(
      passNumber: 'PASS 02 / 03',
      statusBadge: 'INSPECT',
      icon: Icons.hub_rounded,
      kicker: onboardingPage2Title,
      headline: onboardingPage2Headline,
      body: onboardingPage2Body,
      stubLeftLabel: 'SDK SCAN',
      stubLeftValue: 'DATA PRACTICES',
      stubRightLabel: 'VISIBILITY',
      stubRightValue: '100% CLEAR',
    ),
    _OnboardingPageData(
      passNumber: 'PASS 03 / 03',
      statusBadge: 'CLEARED',
      icon: Icons.verified_rounded,
      kicker: onboardingPage3Title,
      headline: onboardingPage3Headline,
      body: onboardingPage3Body,
      stubLeftLabel: 'OUTPUTS',
      stubLeftValue: 'XCPRIVACY · POLICY',
      stubRightLabel: 'STATUS',
      stubRightValue: 'READY',
      isCleared: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _checkOnboardingStatus();
  }

  void _checkOnboardingStatus() {
    try {
      if (!Hive.isBoxOpen('settings')) return;
      final box = Hive.box('settings');
      final done = box.get('onboardingDone', defaultValue: false);
      if (done == true) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            context.go('/home');
          }
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;

    return Scaffold(
      backgroundColor: colors.ink,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
              child: Row(
                children: [
                  _PageIndicator(
                    currentPage: _currentPage,
                    totalPages: _pages.length,
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _completeOnboarding,
                    style: TextButton.styleFrom(
                      foregroundColor: colors.signal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                    child: Text(
                      'Skip',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: colors.signal,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (int page) {
                  setState(() => _currentPage = page);
                },
                itemBuilder: (context, index) {
                  return _OnboardingTicketPage(
                    data: _pages[index],
                    scaffoldBackground: colors.ink,
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  text: _currentPage < _pages.length - 1
                      ? 'Continue'
                      : 'Get Started',
                  onPressed: _currentPage < _pages.length - 1
                      ? _onContinue
                      : _completeOnboarding,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onContinue() {
    HapticFeedback.lightImpact();
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    } else {
      _completeOnboarding();
    }
  }

  Future<void> _completeOnboarding() async {
    HapticFeedback.mediumImpact();
    try {
      if (Hive.isBoxOpen('settings')) {
        final box = Hive.box('settings');
        await box.put('onboardingDone', true);
      }
    } catch (_) {}
    if (!mounted) return;
    context.go('/home');
  }
}

class _OnboardingPageData {
  final String passNumber;
  final String statusBadge;
  final IconData icon;
  final String kicker;
  final String headline;
  final String body;
  final String stubLeftLabel;
  final String stubLeftValue;
  final String stubRightLabel;
  final String stubRightValue;
  final bool isCleared;

  const _OnboardingPageData({
    required this.passNumber,
    required this.statusBadge,
    required this.icon,
    required this.kicker,
    required this.headline,
    required this.body,
    required this.stubLeftLabel,
    required this.stubLeftValue,
    required this.stubRightLabel,
    required this.stubRightValue,
    this.isCleared = false,
  });
}

class _OnboardingTicketPage extends StatelessWidget {
  final _OnboardingPageData data;
  final Color scaffoldBackground;

  const _OnboardingTicketPage({
    required this.data,
    required this.scaffoldBackground,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final accentColor = data.isCleared ? colors.cleared : colors.signal;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Center(
        child: SingleChildScrollView(
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 440),
            decoration: BoxDecoration(
              color: colors.paper,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: colors.hairline, width: 1),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(21),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                // Top boarding-pass header strip
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 0),
                  child: Row(
                    children: [
                      Text(
                        data.passNumber,
                        style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.0,
                          color: colors.paperMuted,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: accentColor.withValues(alpha: 0.5),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          data.statusBadge,
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                            color: colors.paperInk,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Main ticket body
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: accentColor.withValues(alpha: 0.4),
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          data.icon,
                          size: 34,
                          color: colors.paperInk,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        data.kicker,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.4,
                          color: colors.paperMuted,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        data.headline,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'InstrumentSerif',
                          fontSize: 32,
                          height: 36 / 32,
                          fontWeight: FontWeight.w400,
                          letterSpacing: -0.3,
                          color: colors.paperInk,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        data.body,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 15,
                          height: 22 / 15,
                          fontWeight: FontWeight.w500,
                          color: colors.paperMuted,
                        ),
                      ),
                    ],
                  ),
                ),

                // Ticket perforation divider with side notches
                SizedBox(
                  height: 24,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: CustomPaint(
                          size: const Size(double.infinity, 2),
                          painter: _DashedLinePainter(color: colors.paperMuted),
                        ),
                      ),
                      Positioned(
                        left: -12,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: scaffoldBackground,
                            shape: BoxShape.circle,
                            border: Border.all(color: colors.hairline, width: 1),
                          ),
                        ),
                      ),
                      Positioned(
                        right: -12,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: scaffoldBackground,
                            shape: BoxShape.circle,
                            border: Border.all(color: colors.hairline, width: 1),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Bottom ticket stub
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              data.stubLeftLabel,
                              style: TextStyle(
                                fontFamily: 'JetBrainsMono',
                                fontSize: 10,
                                letterSpacing: 1.0,
                                color: colors.paperMuted,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              data.stubLeftValue,
                              style: TextStyle(
                                fontFamily: 'JetBrainsMono',
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: colors.paperInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            data.stubRightLabel,
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 10,
                              letterSpacing: 1.0,
                              color: colors.paperMuted,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            data.stubRightValue,
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: colors.paperInk,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  final Color color;

  const _DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.45)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const dashWidth = 6.0;
    const dashGap = 5.0;
    double x = 0.0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset((x + dashWidth).clamp(0.0, size.width), size.height / 2),
        paint,
      );
      x += dashWidth + dashGap;
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter old) => old.color != color;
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
      mainAxisSize: MainAxisSize.min,
      children: List.generate(totalPages, (index) {
        final isActive = index == currentPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          margin: const EdgeInsets.only(right: 6),
          width: isActive ? 32 : 16,
          height: 5,
          decoration: BoxDecoration(
            color: isActive ? colors.signal : colors.hairline,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}
