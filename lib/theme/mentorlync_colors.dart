import 'package:flutter/material.dart';

/// MentorLync design tokens.
///
/// Locked palette per the project spec: **teal + white only**. Every other
/// shade below is a neutral (grey/black at varying opacity) needed purely
/// for text-contrast and surface separation — never treat them as
/// additional brand colors.
class MentorLyncColors {
  MentorLyncColors._();

  /// Primary brand color — used for every CTA, active state, icon accent,
  /// and progress indicator.
  static const Color teal = Color(0xFF0D9488);

  /// Soft tint of [teal], used for chip/badge backgrounds and subtle
  /// highlighted surfaces (never as a stand-alone accent).
  static const Color tealTint = Color(0xFFE6F5F3);

  /// Slightly deeper tint, used for "active/selected" pill states
  /// (e.g. the pressed Speaker button in the call card).
  static const Color tealTintStrong = Color(0xFFB8E6E0);

  /// Base surface color for the whole app.
  static const Color white = Color(0xFFFFFFFF);

  /// Neutral ink colors (not brand colors — required for WCAG AA contrast).
  static const Color ink = Color(0xFF111111);
  static const Color inkMuted = Color(0xFF6B7280);
  static const Color inkFaint = Color(0xFF9CA3AF);

  /// Neutral surfaces for cards/dividers/track backgrounds.
  static const Color surfaceGrey = Color(0xFFF6F7F8);
  static const Color surfaceGreyStrong = Color(0xFFEFF1F3);
  static const Color divider = Color(0xFFE5E7EB);

  /// Functional-only colors (never used as decoration) for star ratings
  /// and the online-status dot.
  static const Color star = Color(0xFFF5A623);
  static const Color onlineGreen = Color(0xFF22C55E);
}

/// Shared text styles so every screen renders headline/body copy identically.
class MentorLyncText {
  MentorLyncText._();

  static const String fontFamily = 'Inter';

  static const TextStyle headline = TextStyle(
    fontFamily: fontFamily,
    fontSize: 26,
    fontWeight: FontWeight.w700,
    height: 1.25,
    color: MentorLyncColors.ink,
  );

  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: MentorLyncColors.inkMuted,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: MentorLyncColors.inkFaint,
  );

  static const TextStyle label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
    color: MentorLyncColors.teal,
  );
}
