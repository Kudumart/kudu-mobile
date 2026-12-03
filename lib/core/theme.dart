import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kudu/core/design_system/components/kudu_page_transitions.dart';
import 'package:kudu/core/design_system/design_system.dart';

abstract class UiTheme {
  static final ThemeData light = ThemeData(
    useMaterial3: true,
    fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: KuduPageTransitionsBuilder(),
        // Native iOS motion keeps the edge swipe-back gesture.
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: KuduPageTransitionsBuilder(),
        TargetPlatform.windows: KuduPageTransitionsBuilder(),
      },
    ),
    colorScheme: ColorScheme.fromSeed(
      seedColor: KuduColors.primary,
      primary: KuduColors.primary,
      secondary: KuduColors.navy,
      surface: KuduColors.surface,
      error: KuduColors.danger,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: KuduColors.ink,
    ),
    scaffoldBackgroundColor: KuduColors.cream,
    textTheme: KuduTypography.textTheme,
    dividerTheme: const DividerThemeData(
      color: KuduColors.borderSubtle,
      thickness: 1,
      space: 1,
    ),
    cardTheme: CardThemeData(
      color: KuduColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: KuduRadii.circular(KuduRadii.lg),
        side: const BorderSide(color: KuduColors.borderSubtle),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      modalBackgroundColor: KuduColors.surface,
      backgroundColor: KuduColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(KuduRadii.xxl),
        ),
      ),
    ),
    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: KuduColors.cream,
      surfaceTintColor: Colors.transparent,
      foregroundColor: KuduColors.ink,
      centerTitle: false,
      titleSpacing: 12,
      leadingWidth: 64,
      titleTextStyle: KuduTypography.headlineMedium,
    ),
    tabBarTheme: TabBarThemeData(
      dividerColor: Colors.transparent,
      labelColor: KuduColors.ink,
      unselectedLabelColor: KuduColors.muted,
      indicatorColor: KuduColors.primary,
      labelStyle: KuduTypography.labelMedium.copyWith(fontWeight: FontWeight.w700),
      unselectedLabelStyle: KuduTypography.labelMedium,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: KuduColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      highlightElevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: KuduRadii.circular(KuduRadii.lg),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: KuduColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: KuduRadii.circular(KuduRadii.xl),
      ),
      titleTextStyle: KuduTypography.headlineMedium,
      contentTextStyle: KuduTypography.bodyMedium,
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: KuduColors.primaryDark,
        textStyle: KuduTypography.labelLarge,
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: KuduColors.primary,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: KuduColors.navy,
      contentTextStyle: KuduTypography.labelMedium.copyWith(color: Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: KuduRadii.circular(KuduRadii.md),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: KuduColors.surface,
      selectedColor: KuduColors.navy,
      side: const BorderSide(color: KuduColors.border),
      shape: RoundedRectangleBorder(
        borderRadius: KuduRadii.circular(KuduRadii.pill),
      ),
      labelStyle: KuduTypography.labelMedium,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: KuduColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      hintStyle: KuduTypography.bodyMedium.copyWith(color: KuduColors.textLight),
      border: OutlineInputBorder(
        borderRadius: KuduRadii.circular(KuduRadii.md),
        borderSide: const BorderSide(color: KuduColors.border, width: 1.2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: KuduRadii.circular(KuduRadii.md),
        borderSide: const BorderSide(color: KuduColors.border, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: KuduRadii.circular(KuduRadii.md),
        borderSide: const BorderSide(color: KuduColors.primary, width: 1.6),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 52),
        foregroundColor: KuduColors.navy,
        backgroundColor: KuduColors.surface,
        side: const BorderSide(color: KuduColors.border, width: 1.4),
        shape: RoundedRectangleBorder(
          borderRadius: KuduRadii.circular(KuduRadii.button),
        ),
        textStyle: KuduTypography.labelLarge,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 52),
        elevation: 0,
        backgroundColor: KuduColors.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: KuduRadii.circular(KuduRadii.button),
        ),
        textStyle: KuduTypography.labelLarge.copyWith(color: Colors.white),
      ),
    ),
  );
}
