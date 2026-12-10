/// Color tokens for the Submitra app (exact hex values from the spec).
import 'package:flutter/material.dart';

class SubmitraColors {
  /// Dark theme (default): Scaffold background
  final Color ink;
  /// Sheets, inputs, list sections
  final Color surface;
  /// Pressed state, nested cards
  final Color surfaceRaised;
  /// 1px borders & dividers
  final Color hairline;
  /// Ticket cards (boarding passes)
  final Color paper;
  /// Text on paper
  final Color paperInk;
  /// Secondary text on paper
  final Color paperMuted;
  /// Main text on ink
  final Color textPrimary;
  /// Secondary text
  final Color textSecondary;
  /// Hints, disabled
  final Color textTertiary;
  /// Primary actions, focus, active tab
  final Color signal;
  /// Text/icons on signal
  final Color onSignal;
  /// Passed items, score ≥ 85
  final Color cleared;
  /// Score 50–84
  final Color hold;
  /// Failures, score < 50, stamp red
  final Color rejected;
  /// Info notes, links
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

  /// Light theme colors
  factory SubmitraColors.light() => SubmitraColors(
    ink: Color(0xF6F3EC),
    surface: Color(0xFFFFFF),
    surfaceRaised: Color(0xEFEAE0),
    hairline: Color(0xDDD6C8),
    paper: Color(0xFFFFFF),
    paperInk: Color(0x14181D),
    paperMuted: Color(0x6B6459),
    textPrimary: Color(0x14181D),
    textSecondary: Color(0x4F5A66),
    textTertiary: Color(0x8D96A0),
    signal: Color(0xC77D00),
    onSignal: Color(0xFFFFFF),
    cleared: Color(0x128A5A),
    hold: Color(0xC77D00),
    rejected: Color(0xD63B3B),
    info: Color(0x1F6FC9),
  );

  /// Dark theme colors
  factory SubmitraColors.dark() => SubmitraColors(
    ink: Color(0x0E1116),
    surface: Color(0x161B22),
    surfaceRaised: Color(0x1E252E),
    hairline: Color(0x2A323C),
    paper: Color(0xF3EEE3),
    paperInk: Color(0x1A1D21),
    paperMuted: Color(0x6B6459),
    textPrimary: Color(0xE8EDF2),
    textSecondary: Color(0x9AA6B2),
    textTertiary: Color(0x5C6773),
    signal: Color(0xFFB547),
    onSignal: Color(0x1A1205),
    cleared: Color(0x3DDC97),
    hold: Color(0xFFB547),
    rejected: Color(0xFF5D5D),
    info: Color(0x6CB4FF),
  );

  Color get activeColor => signal;
  Color get inactiveColor => textTertiary;

  @override
  String toString() => 'SubmitraColors{ink=$ink, surface=$surface, ...}';
}