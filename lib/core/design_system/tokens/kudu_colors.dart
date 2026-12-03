import 'package:flutter/material.dart';

/// Single source of truth for all KuduMart Mobile colors.
/// Mirrors Kudumart_next's warm cream, deep navy, and brand orange palette.
/// Edit values here to re-theme the entire app.
abstract class KuduColors {
  // Brand Primary (Orange)
  static const Color primary = Color(0xFFF36B31);
  static const Color primaryDark = Color(0xFFDD5821);
  static const Color primaryLight = Color(0xFFFFB98C);
  static const Color primarySoft = Color(0xFFFFF0E8);
  static const Color primaryBorder = Color(0xFFFBDACA);

  // Brand Secondary (Deep Navy)
  static const Color navy = Color(0xFF172642);
  static const Color navyDark = Color(0xFF14223C);
  static const Color navySoft = Color(0xFF253552);
  static const Color navyMuted = Color(0xFF2B3E59);

  // Canvas & Surfaces
  static const Color cream = Color(0xFFF8F7F3);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFFAFBFB);
  static const Color surfaceMuted = Color(0xFFF3F4F6);
  static const Color border = Color(0xFFE5E8E9);
  static const Color borderSubtle = Color(0xFFEDF0F1);

  // Text Hierarchy
  static const Color ink = Color(0xFF17233C);
  static const Color textSecondary = Color(0xFF536277);
  static const Color muted = Color(0xFF748092);
  static const Color textLight = Color(0xFF9AA4AF);
  static const Color textOnDark = Color(0xFFFFFFFF);
  static const Color textOnDarkMuted = Color(0xFFB8C5D7);

  // Semantic States
  static const Color success = Color(0xFF2CA572);
  static const Color successSoft = Color(0xFFEAF7F1);
  static const Color danger = Color(0xFFD65047);
  static const Color dangerSoft = Color(0xFFFFF0ED);
  static const Color warning = Color(0xFFEFA637);
  static const Color warningSoft = Color(0xFFFFF9EB);
  static const Color info = Color(0xFF3979C8);
  static const Color infoSoft = Color(0xFFEBF3FC);

  // Soft Editorial Pastels (for category & feature cards)
  static const Color pastelBlue = Color(0xFFE9F0F5);
  static const Color pastelPeach = Color(0xFFF8E7DD);
  static const Color pastelSage = Color(0xFFE5E9DF);
  static const Color pastelRose = Color(0xFFF5E9EB);
  static const Color pastelLavender = Color(0xFFE6E6F2);

  // Overlays & Scrims
  static const Color scrim = Color(0xB310213B);
}
