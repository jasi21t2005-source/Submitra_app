/// Spacing scale values for the Submitra app.
/// Scale: 0, 4, 8, 12, 16, 20, 24, 32, 40
class SubmitraSpacing {
  /// Screen horizontal padding (20 by spec)
  final int screenHorizontalPadding;
  /// Available spacing scale values
  final List<int> scale;

  const SubmitraSpacing({
    required this.screenHorizontalPadding,
    required this.scale,
  });

  /// Light theme spacing (default)
  factory SubmitraSpacing.light() => const SubmitraSpacing(
    screenHorizontalPadding: 20,
    scale: [0, 4, 8, 12, 16, 20, 24, 32, 40],
  );

  /// Dark theme spacing (same scale)
  factory SubmitraSpacing.dark() => const SubmitraSpacing(
    screenHorizontalPadding: 20,
    scale: [0, 4, 8, 12, 16, 20, 24, 32, 40],
  );

  /// Interpolate between light and dark spacing
  SubmitraSpacing copyWith({
    int? screenHorizontalPadding,
    List<int>? scale,
  }) =>
      SubmitraSpacing(
        screenHorizontalPadding: screenHorizontalPadding ?? this.screenHorizontalPadding,
        scale: scale ?? this.scale,
      );

  /// Linear interpolation between two spacing sets
  SubmitraSpacing lerp(covariant SubmitraSpacing? other, double t) =>
      other == null
          ? SubmitraSpacing.light()
          : SubmitraSpacing(
              screenHorizontalPadding: lerpDoubleDouble(
                screenHorizontalPadding,
                other.screenHorizontalPadding,
                t,
              ).round(),
              scale: scale,
            );

  static double lerpDoubleDouble(int a, int b, double t) => a + (b - a) * t;
}