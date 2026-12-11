import 'package:flutter/material.dart';
import '../router.dart';
import '../theme/submitra_theme.dart';

/// AppScaffold - ink background, safe areas respected, custom large serif title that collapses
/// into a compact Manrope 17/600 title on scroll (custom SliverAppBar behavior).
/// Back button = Icons.arrow_back_ios_new_rounded, size 20.
class AppScaffold extends StatelessWidget {
  final Widget? body;
  final Widget? bottomNavigationBar;
  final PreferredSizeWidget? appBar;
  final String? largeTitle; // displayed as displayL in sliver
  final bool? automaticallyImplyLeading;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;

  const AppScaffold({
    super.key,
    this.body,
    this.bottomNavigationBar,
    this.appBar,
    this.largeTitle,
    this.automaticallyImplyLeading,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: colors.ink,
      appBar: _buildAppBar(context, colors, isDark),
      body: body,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
    );
  }

  AppBar _buildAppBar(BuildContext context, SubmitraColors colors, bool isDark) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      toolbarHeight: kToolbarHeight + 16,
      automaticallyImplyLeading: automaticallyImplyLeading ?? true,
      title: largeTitle != null
          ? AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: largeTitle != null
                  ? Text(
                      largeTitle!,
                      style: isDark
                          ? TextStyle(
                              fontFamily: 'InstrumentSerif',
                              fontSize: 40,
                              height: 44 / 40,
                              fontWeight: FontWeight.w400,
                              letterSpacing: -0.5,
                              color: colors.textPrimary,
                            )
                          : const TextStyle(
                              fontFamily: 'InstrumentSerif',
                              fontSize: 40,
                              height: 44 / 40,
                              fontWeight: FontWeight.w400,
                              letterSpacing: -0.5,
                              color: Color(0xFF14181D),
                            ),
                    )
                  : const SizedBox.shrink(),
            )
          : null,
      leading: automaticallyImplyLeading != false
          ? IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 20,
                color: colors.textPrimary,
              ),
              onPressed: () => safePop(context),
            )
          : null,
      actions: [],
    );
  }
}