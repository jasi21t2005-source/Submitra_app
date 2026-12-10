import 'package:flutter/material.dart';

/// Standard stopwords for quality meter feature detection.
const String _stopwords = {
  'the', 'a', 'an', 'and', 'or', 'but', 'is', 'are', 'was', 'were',
  'be', 'been', 'being', 'to', 'of', 'in', 'for', 'on', 'with',
  'as', 'by', 'at', 'from', 'up', 'into', 'over', 'about',
  'via', 'via',
};

/// Typography styles for the Submitra app.
class SubmitraTypography {
  /// Display Large - Instrument Serif, 40/44, 400, -0.5 tracking
  final TextStyle displayL;

  /// Display Medium - Instrument Serif, 30/34, 400, -0.3 tracking
  final TextStyle displayM;

  /// Title Large - Manrope 20/26, 700, -0.2 tracking
  final TextStyle titleL;

  /// Title Medium - Manrope 17/22, 600, tracking 0
  final TextStyle titleM;

  /// Body - Manrope 15/22, 500, tracking 0
  final TextStyle body;

  /// Body Small - Manrope 13/18, 500, tracking 0
  final TextStyle bodySmall;

  /// Label - Manrope 12/16, 700, +1.2 tracking, UPPERCASE
  final TextStyle label;

  /// Mono - JetBrains Mono 13/19, 400, tracking 0
  final TextStyle mono;

  /// Mono Large - JetBrains Mono 28/32, 600, -0.5 tracking (scores)
  final TextStyle monoL;

  const SubmitraTypography._({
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

  /// Light theme typography
  factory SubmitraTypography.light() => SubmitraTypography._(
    displayL: TextStyle(
      fontFamily: 'InstrumentSerif',
      fontSize: 40,
      height: 44 / 40,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.5,
      color: Color(0x14181D),
    ),
    displayM: TextStyle(
      fontFamily: 'InstrumentSerif',
      fontSize: 30,
      height: 34 / 30,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.3,
      color: Color(0x14181D),
    ),
    titleL: TextStyle(
      fontFamily: 'Manrope',
      fontSize: 20,
      height: 26 / 20,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
      color: Color(0x14181D),
    ),
    titleM: TextStyle(
      fontFamily: 'Manrope',
      fontSize: 17,
      height: 22 / 17,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      color: Color(0x14181D),
    ),
    body: TextStyle(
      fontFamily: 'Manrope',
      fontSize: 15,
      height: 22 / 15,
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
      color: Color(0x14181D),
    ),
    bodySmall: TextStyle(
      fontFamily: 'Manrope',
      fontSize: 13,
      height: 18 / 13,
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
      color: Color(0x14181D),
    ),
    label: TextStyle(
      fontFamily: 'Manrope',
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.2,
      color: Color(0x14181D),
    ),
    mono: TextStyle(
      fontFamily: 'JetBrainsMono',
      fontSize: 13,
      height: 19 / 13,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      color: Color(0x14181D),
    ),
    monoL: TextStyle(
      fontFamily: 'JetBrainsMono',
      fontSize: 28,
      height: 32 / 28,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.5,
      color: Color(0x14181D),
    ),
  );

  /// Dark theme typography
  factory SubmitraTypography.dark() => SubmitraTypography._(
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
}