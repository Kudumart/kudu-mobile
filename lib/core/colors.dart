import 'package:flutter/material.dart';
import 'package:kudu/core/design_system/tokens/kudu_colors.dart';

/// Backward-compatible color aliases pointing to [KuduColors].
/// Prefer importing `package:kudu/core/design_system/design_system.dart`
/// and using [KuduColors] directly in redesigned screens.
abstract class AppUiColor {
  static const Color primary = KuduColors.primary;
  static const Color buttonFillGrey200 = KuduColors.surfaceMuted;
  static const Color grey50 = KuduColors.surfaceAlt;
  static const Color textBlue = KuduColors.info;
  static const Color iconBlack = KuduColors.muted;
  static const Color borderline = KuduColors.border;
  static const Color ghostWhite = KuduColors.cream;
}
