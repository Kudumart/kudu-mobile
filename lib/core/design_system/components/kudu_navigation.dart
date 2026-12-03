import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The single way to open a screen that has no typed go_router route.
///
/// * Always pushes on the ROOT navigator, so pushed screens cover the
///   bottom navigation dock (tabs show the dock, everything else doesn't).
/// * Uses [MaterialPageRoute], which picks up the app-wide page transition
///   from the theme — the same motion as every typed route.
abstract class KuduNav {
  static Future<T?> push<T>(
    BuildContext context,
    Widget page, {
    bool fullscreenDialog = false,
  }) {
    return Navigator.of(context, rootNavigator: true).push<T>(
      MaterialPageRoute<T>(
        builder: (_) => page,
        fullscreenDialog: fullscreenDialog,
      ),
    );
  }

  static Future<T?> replace<T, R>(BuildContext context, Widget page) {
    return Navigator.of(context, rootNavigator: true).pushReplacement<T, R>(
      MaterialPageRoute<T>(builder: (_) => page),
    );
  }

  /// Returns to the Home tab from anywhere.
  ///
  /// Screens opened with [push] sit on the root navigator outside
  /// go_router's page list, so `go('/home')` alone can't remove them when
  /// Home is already the router's location. Close them first, then go.
  static void goHome(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
    router?.go('/home');
  }
}
