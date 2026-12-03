import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'kudu_colors.dart';

/// Centralized typography scale for KuduMart Mobile.
/// Uses Plus Jakarta Sans — crisp, modern editorial commerce typography.
/// Edit the base font here to re-theme typography across the entire app.
abstract class KuduTypography {
  static const String fontFamily = 'Plus Jakarta Sans';

  static TextStyle _base({
    required double size,
    required FontWeight weight,
    double? height,
    double? letterSpacing,
    Color color = KuduColors.ink,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  static TextStyle get displayLarge => _base(
        size: 32,
        weight: FontWeight.w800,
        height: 1.12,
        letterSpacing: -0.9,
      );

  static TextStyle get displayMedium => _base(
        size: 26,
        weight: FontWeight.w800,
        height: 1.18,
        letterSpacing: -0.7,
      );

  static TextStyle get headlineLarge => _base(
        size: 22,
        weight: FontWeight.w700,
        height: 1.24,
        letterSpacing: -0.5,
      );

  static TextStyle get headlineMedium => _base(
        size: 18,
        weight: FontWeight.w700,
        height: 1.28,
        letterSpacing: -0.35,
      );

  static TextStyle get titleLarge => _base(
        size: 16,
        weight: FontWeight.w700,
        height: 1.32,
        letterSpacing: -0.25,
      );

  static TextStyle get titleMedium => _base(
        size: 14,
        weight: FontWeight.w600,
        height: 1.38,
        letterSpacing: -0.1,
      );

  static TextStyle get bodyLarge => _base(
        size: 15,
        weight: FontWeight.w400,
        height: 1.55,
        color: KuduColors.textSecondary,
      );

  static TextStyle get bodyMedium => _base(
        size: 13.5,
        weight: FontWeight.w400,
        height: 1.5,
        color: KuduColors.textSecondary,
      );

  static TextStyle get bodySmall => _base(
        size: 12,
        weight: FontWeight.w400,
        height: 1.45,
        color: KuduColors.muted,
      );

  static TextStyle get labelLarge => _base(
        size: 14.5,
        weight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.1,
      );

  static TextStyle get labelMedium => _base(
        size: 12.5,
        weight: FontWeight.w600,
        height: 1.2,
      );

  static TextStyle get eyebrow => _base(
        size: 11,
        weight: FontWeight.w800,
        height: 1.2,
        letterSpacing: 1.4,
        color: KuduColors.primary,
      );

  static TextTheme get textTheme => GoogleFonts.plusJakartaSansTextTheme(
        TextTheme(
          displayLarge: displayLarge,
          displayMedium: displayMedium,
          headlineLarge: headlineLarge,
          headlineMedium: headlineMedium,
          titleLarge: titleLarge,
          titleMedium: titleMedium,
          bodyLarge: bodyLarge,
          bodyMedium: bodyMedium,
          bodySmall: bodySmall,
          labelLarge: labelLarge,
          labelMedium: labelMedium,
        ),
      );
}
