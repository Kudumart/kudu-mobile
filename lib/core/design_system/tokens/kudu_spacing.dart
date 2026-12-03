import 'package:flutter/material.dart';

/// Centralized spacing, border-radius, and elevation shadow tokens.
/// Edit values here to adjust rhythm, roundness, and depth app-wide.
abstract class KuduSpacing {
  static const double xxs = 2.0;
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double base = 16.0;
  static const double lg = 20.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
  static const double xxxl = 40.0;

  /// Standard horizontal screen margin
  static const double screenX = 20.0;

  static const EdgeInsets pagePadding =
      EdgeInsets.symmetric(horizontal: screenX);
}

abstract class KuduRadii {
  static const double xs = 8.0;
  static const double sm = 10.0;
  static const double md = 14.0;
  static const double lg = 18.0;
  static const double xl = 24.0;
  static const double xxl = 28.0;
  static const double pill = 999.0;

  /// Default well-rounded radius for buttons
  static const double button = pill;

  static BorderRadius circular(double r) => BorderRadius.circular(r);
}

abstract class KuduShadows {
  static List<BoxShadow> get card => [
        BoxShadow(
          color: const Color(0xFF172642).withValues(alpha: 0.05),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];

  static List<BoxShadow> get elevated => [
        BoxShadow(
          color: const Color(0xFF172642).withValues(alpha: 0.12),
          blurRadius: 28,
          offset: const Offset(0, 12),
        ),
      ];

  static List<BoxShadow> get primaryGlow => [
        BoxShadow(
          color: const Color(0xFFF36B31).withValues(alpha: 0.28),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get bottomNav => [
        BoxShadow(
          color: const Color(0xFF172642).withValues(alpha: 0.08),
          blurRadius: 20,
          offset: const Offset(0, -4),
        ),
      ];
}
