import 'package:flutter/material.dart';

/// Theme extension for colors.
///
/// This extension provides the color scheme used throughout the Submitra app.
class SubmitraColors extends ThemeExtension<SubmitraColors> {
  final Color ink;
  final Color surface;
  final Color surfaceRaised;
  final Color hairline;
  final Color paper;
  final Color paperInk;
  final Color paperMuted;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color signal;
  final Color onSignal;
  final Color cleared;
  final Color hold;
  final Color rejected;
  final Color info;

  const SubmitraColors({
    required this.ink,
    required this.surface,
    required this.surfaceRaised,
    required this.hairline,
    required this.paper,
    required this.paperInk,
    required this.paperMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.signal,
    required this.onSignal,
    required this.cleared,
    required this.hold,
    required this.rejected,
    required this.info,
  });

  factory SubmitraColors.light() => SubmitraColors(
    ink: const Color(0xF6F3EC),
    surface: const Color(0xFFFFFF),
    surfaceRaised: const Color(0xEFEAE0),
    hairline: const Color(0xDDD6C8),
    paper: const Color(0xFFFFFF),
    paperInk: const Color(0x14181D),
    paperMuted: const Color(0x6B6459),
    textPrimary: const Color(0x14181D),
    textSecondary: const Color(0x4F5A66),
    textTertiary: const Color(0x8D96A0),
    signal: const Color(0xC77D00),
    onSignal: const Color(0xFFFFFF),
    cleared: const Color(0x128A5A),
    hold: const Color(0xC77D00),
    rejected: const Color(0xD63B3B),
    info: const Color(0x1F6FC9),
  );

  factory SubmitraColors.dark() => SubmitraColors(
    ink: const Color(0x0E1116),
    surface: const Color(0x161B22),
    surfaceRaised: const Color(0x1E252E),
    hairline: const Color(0x2A323C),
    paper: const Color(0xF3EEE3),
    paperInk: const Color(0x1A1D21),
    paperMuted: const Color(0x6B6459),
    textPrimary: const Color(0xE8EDF2),
    textSecondary: const Color(0x9AA6B2),
    textTertiary: const Color(0x5C6773),
    signal: const Color(0xFFB547),
    onSignal: const Color(0x1A1205),
    cleared: const Color(0x3DDC97),
    hold: const Color(0xFFB547),
    rejected: const Color(0xFF5D5D),
    info: const Color(0x6CB4FF),
  );

  @override
  SubmitraColors copyWith({
    Color? ink,
    Color? surface,
    Color? surfaceRaised,
    Color? hairline,
    Color? paper,
    Color? paperInk,
    Color? paperMuted,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? signal,
    Color? onSignal,
    Color? cleared,
    Color? hold,
    Color? rejected,
    Color? info,
  }) =>
      SubmitraColors(
        ink: ink ?? this.ink,
        surface: surface ?? this.surface,
        surfaceRaised: surfaceRaised ?? this.surfaceRaised,
        hairline: hairline ?? this.hairline,
        paper: paper ?? this.paper,
        paperInk: paperInk ?? this.paperInk,
        paperMuted: paperMuted ?? this.paperMuted,
        textPrimary: textPrimary ?? this.textPrimary,
        textSecondary: textSecondary ?? this.textSecondary,
        textTertiary: textTertiary ?? this.textTertiary,
        signal: signal ?? this.signal,
        onSignal: onSignal ?? this.onSignal,
        cleared: cleared ?? this.cleared,
        hold: hold ?? this.hold,
        rejected: rejected ?? this.rejected,
        info: info ?? this.info,
      );

  @override
  SubmitraColors lerp(covariant SubmitraColors? other, double t) {
    if (other == null) {
      // Interpolate against default light or dark
      return SubmitraColors.lerpLight(t);
    }
    return SubmitraColors(
      ink: Color.lerp(ink, other.ink, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      paper: Color.lerp(paper, other.paper, t)!,
      paperInk: Color.lerp(paperInk, other.paperInk, t)!,
      paperMuted: Color.lerp(paperMuted, other.paperMuted, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      signal: Color.lerp(signal, other.signal, t)!,
      onSignal: Color.lerp(onSignal, other.onSignal, t)!,
      cleared: Color.lerp(cleared, other.cleared, t)!,
      hold: Color.lerp(hold, other.hold, t)!,
      rejected: Color.lerp(rejected, other.rejected, t)!,
      info: Color.lerp(info, other.info, t)!,
    );
  }

  static SubmitraColors lerpLight(double t) =>
      SubmitraColors.light().copyWith(
        ink: Color.lerp(SubmitraColors.light().ink, const Color(0xFFF6F3EC), t)!,
        surface: Color.lerp(SubmitraColors.light().surface, const Color(0xFFFFFFFF), t)!,
        hairline: Color.lerp(SubmitraColors.light().hairline, const Color(0xFFDDD6C8), t)!,
      );

  static SubmitraColors lerpDark(double t) =>
      SubmitraColors.dark().copyWith(
        ink: Color.lerp(SubmitraColors.dark().ink, const Color(0xFF0E1116), t)!,
        surface: Color.lerp(SubmitraColors.dark().surface, const Color(0xFF161B22), t)!,
        hairline: Color.lerp(SubmitraColors.dark().hairline, const Color(0xFF2A323C), t)!,
      );
}

/// Theme extension for typography (line heights, etc.).
class SubmitraTypography extends ThemeExtension<SubmitraTypography> {
  final TextStyle displayL;
  final TextStyle displayM;
  final TextStyle titleL;
  final TextStyle titleM;
  final TextStyle body;
  final TextStyle bodySmall;
  final TextStyle label;
  final TextStyle mono;
  final TextStyle monoL;

  const SubmitraTypography({
    required this.displayL,
    required this.displayM,
    required this.titleL,
    required this.titleM,
    required this.body,
    required this.bodySmall,
    required this.label,
    required this.mono,
    required this.monoL,
  });

  factory SubmitraTypography.light() => SubmitraTypography(
    displayL: TextStyle(
      fontFamily: 'InstrumentSerif',
      fontSize: 40,
      height: 44 / 40,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.5,
      color: Colors.black87,
    ),
    displayM: TextStyle(
      fontFamily: 'InstrumentSerif',
      fontSize: 30,
      height: 34 / 30,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.3,
      color: Colors.black87,
    ),
    titleL: TextStyle(
      fontFamily: 'Manrope',
      fontSize: 20,
      height: 26 / 20,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
      color: Colors.black87,
    ),
    titleM: TextStyle(
      fontFamily: 'Manrope',
      fontSize: 17,
      height: 22 / 17,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      color: Colors.black87,
    ),
    body: TextStyle(
      fontFamily: 'Manrope',
      fontSize: 15,
      height: 22 / 15,
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
      color: Colors.black87,
    ),
    bodySmall: TextStyle(
      fontFamily: 'Manrope',
      fontSize: 13,
      height: 18 / 13,
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
      color: Colors.black87,
    ),
    label: TextStyle(
      fontFamily: 'Manrope',
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.2,
      color: Colors.black87,
    ),
    mono: TextStyle(
      fontFamily: 'JetBrainsMono',
      fontSize: 13,
      height: 19 / 13,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      color: Colors.black87,
    ),
    monoL: TextStyle(
      fontFamily: 'JetBrainsMono',
      fontSize: 28,
      height: 32 / 28,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.5,
      color: Colors.black87,
    ),
  );

  factory SubmitraTypography.dark() => SubmitraTypography(
    displayL: TextStyle(
      fontFamily: 'InstrumentSerif',
      fontSize: 40,
      height: 44 / 40,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.5,
      color: Color(0xE8EDF2),
    ),
    displayM: TextStyle(
      fontFamily: 'InstrumentSerif',
      fontSize: 30,
      height: 34 / 30,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.3,
      color: Color(0xE8EDF2),
    ),
    titleL: TextStyle(
      fontFamily: 'Manrope',
      fontSize: 20,
      height: 26 / 20,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
      color: Color(0xE8EDF2),
    ),
    titleM: TextStyle(
      fontFamily: 'Manrope',
      fontSize: 17,
      height: 22 / 17,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      color: Color(0xE8EDF2),
    ),
    body: TextStyle(
      fontFamily: 'Manrope',
      fontSize: 15,
      height: 22 / 15,
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
      color: Color(0xE8EDF2),
    ),
    bodySmall: TextStyle(
      fontFamily: 'Manrope',
      fontSize: 13,
      height: 18 / 13,
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
      color: Color(0xE8EDF2),
    ),
    label: TextStyle(
      fontFamily: 'Manrope',
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.2,
      color: Color(0xE8EDF2),
    ),
    mono: TextStyle(
      fontFamily: 'JetBrainsMono',
      fontSize: 13,
      height: 19 / 13,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      color: Color(0xE8EDF2),
    ),
    monoL: TextStyle(
      fontFamily: 'JetBrainsMono',
      fontSize: 28,
      height: 32 / 28,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.5,
      color: Color(0xE8EDF2),
    ),
  );

  @override
  SubmitraTypography copyWith({
    TextStyle? displayL,
    TextStyle? displayM,
    TextStyle? titleL,
    TextStyle? titleM,
    TextStyle? body,
    TextStyle? bodySmall,
    TextStyle? label,
    TextStyle? mono,
    TextStyle? monoL,
  }) =>
      SubmitraTypography(
        displayL: displayL ?? this.displayL,
        displayM: displayM ?? this.displayM,
        titleL: titleL ?? this.titleL,
        titleM: titleM ?? this.titleM,
        body: body ?? this.body,
        bodySmall: bodySmall ?? this.bodySmall,
        label: label ?? this.label,
        mono: mono ?? this.mono,
        monoL: monoL ?? this.monoL,
      );

  @override
  SubmitraTypography lerp(covariant SubmitraTypography? other, double t) {
    if (other == null) {
      return SubmitraTypography.lerpLight(t);
    }
    return SubmitraTypography(
      displayL: TextStyle.lerp(displayL, other.displayL, t)!,
      displayM: TextStyle.lerp(displayM, other.displayM, t)!,
      titleL: TextStyle.lerp(titleL, other.titleL, t)!,
      titleM: TextStyle.lerp(titleM, other.titleM, t)!,
      body: TextStyle.lerp(body, other.body, t)!,
      bodySmall: TextStyle.lerp(bodySmall, other.bodySmall, t)!,
      label: TextStyle.lerp(label, other.label, t)!,
      mono: TextStyle.lerp(mono, other.mono, t)!,
      monoL: TextStyle.lerp(monoL, other.monoL, t)!,
    );
  }

  static SubmitraTypography lerpLight(double t) =>
      SubmitraTypography.light().copyWith(
        displayL: TextStyle.lerp(SubmitraTypography.light().displayL, const TextStyle(), t)!,
        displayM: TextStyle.lerp(SubmitraTypography.light().displayM, const TextStyle(), t)!,
      );

  static SubmitraTypography lerpDark(double t) =>
      SubmitraTypography.dark().copyWith(
        displayL: TextStyle.lerp(SubmitraTypography.dark().displayL, const TextStyle(), t)!,
        displayM: TextStyle.lerp(SubmitraTypography.dark().displayM, const TextStyle(), t)!,
      );
}

/// Theme extension for spacing values.
class SubmitraSpacing extends ThemeExtension<SubmitraSpacing> {
  final int screenHorizontalPadding;
  final List<int> scale;

  const SubmitraSpacing({
    required this.screenHorizontalPadding,
    required this.scale,
  });

  factory SubmitraSpacing.light() => const SubmitraSpacing(
    screenHorizontalPadding: 20,
    scale: [0, 4, 8, 12, 16, 20, 24, 32, 40],
  );

  factory SubmitraSpacing.dark() => const SubmitraSpacing(
    screenHorizontalPadding: 20,
    scale: [0, 4, 8, 12, 16, 20, 24, 32, 40],
  );

  @override
  SubmitraSpacing copyWith({
    int? screenHorizontalPadding,
    List<int>? scale,
  }) =>
      SubmitraSpacing(
        screenHorizontalPadding: screenHorizontalPadding ?? this.screenHorizontalPadding,
        scale: scale ?? this.scale,
      );

  @override
  SubmitraSpacing lerp(covariant SubmitraSpacing? other, double t) =>
      other == null
          ? SubmitraSpacing.light()
          : SubmitraSpacing(
              screenHorizontalPadding: screenHorizontalPadding,
              scale: scale,
            );
}

/// Main theme class combining all extensions.
class SubmitraTheme {
  /// The colors extension from the current theme.
  final SubmitraColors colors;
  /// The typography extension from the current theme.
  final SubmitraTypography typography;
  /// The spacing extension from the current theme.
  final SubmitraSpacing spacing;

  /// Const constructor for SubmitraTheme.
  const SubmitraTheme({
    required this.colors,
    required this.typography,
    required this.spacing,
  });

  /// Static method to get the current SubmitraTheme based on the build context.
  /// This is used to access theme colors and extensions from widget build methods.
  static SubmitraTheme of(BuildContext context) {
    // Extract the SubmitraColors extension from the current theme
    final colors = Theme.of(context).extension<SubmitraColors>();
    // Return a new SubmitraTheme instance with the appropriate colors
    // For now, return the light theme as default
    return SubmitraTheme(
      colors: colors ?? SubmitraColors.light(),
      typography: Theme.of(context).extension<SubmitraTypography>() ?? SubmitraTypography.light(),
      spacing: Theme.of(context).extension<SubmitraSpacing>() ?? SubmitraSpacing.light(),
    );
  }

  /// Light theme
  static ThemeData light() => ThemeData(
    useMaterial3: false,
    brightness: Brightness.light,
    scaffoldBackgroundColor: SubmitraColors.light().ink,
    colorScheme: ColorScheme.light(
      primary: SubmitraColors.light().signal,
      onPrimary: SubmitraColors.light().onSignal,
      surface: SubmitraColors.light().surface,
      onSurface: SubmitraColors.light().textPrimary,
    ),
    textTheme: TextTheme(
      bodyLarge: SubmitraTypography.light().body,
      bodyMedium: SubmitraTypography.light().body,
      displayLarge: SubmitraTypography.light().displayL,
      displayMedium: SubmitraTypography.light().displayM,
    ),
    extensions: [
      SubmitraColors.light(),
      SubmitraTypography.light(),
      SubmitraSpacing.light(),
    ],
    inputDecorationTheme: InputDecorationTheme(
      fillColor: SubmitraColors.light().surface,
      filled: true,
      border: OutlineInputBorder(
        borderSide: BorderSide(color: SubmitraColors.light().hairline),
        borderRadius: BorderRadius.circular(10),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: SubmitraColors.light().hairline),
        borderRadius: BorderRadius.circular(10),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: SubmitraColors.light().signal, width: 1.5),
        borderRadius: BorderRadius.circular(10),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Color(0xD63B3B)),
        borderRadius: BorderRadius.circular(10),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: SubmitraColors.light().rejected, width: 1.5),
        borderRadius: BorderRadius.circular(10),
      ),
    ),
  );

  /// Dark theme
  static ThemeData dark() => ThemeData(
    useMaterial3: false,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: SubmitraColors.dark().ink,
    colorScheme: ColorScheme.dark(
      primary: SubmitraColors.dark().signal,
      onPrimary: SubmitraColors.dark().onSignal,
      surface: SubmitraColors.dark().surface,
      onSurface: SubmitraColors.dark().textPrimary,
    ),
    textTheme: TextTheme(
      bodyLarge: SubmitraTypography.dark().body,
      bodyMedium: SubmitraTypography.dark().body,
      displayLarge: SubmitraTypography.dark().displayL,
      displayMedium: SubmitraTypography.dark().displayM,
    ),
    extensions: [
      SubmitraColors.dark(),
      SubmitraTypography.dark(),
      SubmitraSpacing.dark(),
    ],
    inputDecorationTheme: InputDecorationTheme(
      fillColor: SubmitraColors.dark().surface,
      filled: true,
      border: OutlineInputBorder(
        borderSide: BorderSide(color: SubmitraColors.dark().hairline),
        borderRadius: BorderRadius.circular(10),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: SubmitraColors.dark().hairline),
        borderRadius: BorderRadius.circular(10),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: SubmitraColors.dark().signal, width: 1.5),
        borderRadius: BorderRadius.circular(10),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Color(0xD63B3B)),
        borderRadius: BorderRadius.circular(10),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: SubmitraColors.dark().rejected, width: 1.5),
        borderRadius: BorderRadius.circular(10),
      ),
    ),
  );
}